import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import '../models/location_model.dart';
import '../providers/location_provider.dart';

/// Live Geocoding and Search Service.
/// Combines instant local landmark resolution with live global online search (Photon / OSM)
/// allowing users to search anything on Earth and reverse-geocode pins in real-time.
class GeocodingService {
  static final HttpClient _client = HttpClient()
    ..connectionTimeout = const Duration(seconds: 4);

  /// Live Search: searches local database + online global geocoding API in real time.
  static Future<List<LocationModel>> search(
    String query, {
    double? proximityLat,
    double? proximityLng,
  }) async {
    final cleanQuery = query.trim().toLowerCase();
    if (cleanQuery.isEmpty) return [];

    // 1. Instant local matches (0ms response)
    final localMatches = defaultLocations.where((loc) {
      return loc.title.toLowerCase().contains(cleanQuery) ||
          loc.shortName.toLowerCase().contains(cleanQuery) ||
          loc.fullAddress.toLowerCase().contains(cleanQuery);
    }).toList();

    // 2. Online search via Photon (Global OpenStreetMap engine)
    List<LocationModel> onlineMatches = [];
    try {
      final proxParam = (proximityLat != null && proximityLng != null)
          ? '&lat=$proximityLat&lon=$proximityLng'
          : '&lat=21.1959&lon=72.7933'; // Default bias to Surat

      final uri = Uri.parse(
        'https://photon.komoot.io/api/?q=${Uri.encodeComponent(query)}&limit=8$proxParam',
      );

      final request = await _client.getUrl(uri);
      request.headers.set('User-Agent', 'NexHelp/1.0 (contact@nexhelp.com)');
      final response = await request.close().timeout(const Duration(seconds: 3));

      if (response.statusCode == 200) {
        final body = await response.transform(utf8.decoder).join();
        final json = jsonDecode(body) as Map<String, dynamic>;
        final features = (json['features'] as List?) ?? [];

        for (final feat in features) {
          final props = (feat['properties'] as Map<String, dynamic>?) ?? {};
          final geom = (feat['geometry'] as Map<String, dynamic>?) ?? {};
          final coords = (geom['coordinates'] as List?) ?? [];

          if (coords.length >= 2) {
            final lng = (coords[0] as num).toDouble();
            final lat = (coords[1] as num).toDouble();

            final name = props['name']?.toString() ??
                props['street']?.toString() ??
                query;
            final street = props['street']?.toString();
            final district = props['district']?.toString();
            final city = props['city']?.toString() ?? props['county']?.toString();
            final state = props['state']?.toString();
            final postcode = props['postcode']?.toString();
            final country = props['country']?.toString();

            final parts = [
              if (street != null && street != name) street,
              if (district != null) district,
              if (city != null) city,
              if (state != null) state,
              if (postcode != null) postcode,
              if (country != null) country,
            ];

            final fullAddress = parts.isNotEmpty ? parts.join(', ') : name;
            final title = city != null ? '$name, $city' : name;

            onlineMatches.add(
              LocationModel(
                id: 'online_${lat}_${lng}_${DateTime.now().millisecondsSinceEpoch}',
                title: title,
                shortName: name,
                fullAddress: fullAddress,
                tag: props['type']?.toString().toUpperCase() ?? 'Google Maps Location',
                latitude: lat,
                longitude: lng,
                isRecent: false,
              ),
            );
          }
        }
      }
    } catch (_) {
      // Offline fallback: rely on local database
    }

    // Merge and deduplicate results
    final combined = <LocationModel>[...localMatches];
    for (final onl in onlineMatches) {
      if (!combined.any((m) =>
          (m.latitude - onl.latitude).abs() < 0.001 &&
          (m.longitude - onl.longitude).abs() < 0.001)) {
        combined.add(onl);
      }
    }

    return combined.take(7).toList();
  }

  /// Live Reverse Geocoding (Nominatim API): returns exact street, building & postal code.
  static Future<LocationModel?> reverseGeocode(double lat, double lng) async {
    try {
      final uri = Uri.parse(
        'https://nominatim.openstreetmap.org/reverse?lat=$lat&lon=$lng&format=json&zoom=18&addressdetails=1',
      );

      final request = await _client.getUrl(uri);
      request.headers.set('User-Agent', 'NexHelpApp/1.0 (contact@nexhelp.com)');
      final response = await request.close().timeout(const Duration(seconds: 3));

      if (response.statusCode == 200) {
        final body = await response.transform(utf8.decoder).join();
        final json = jsonDecode(body) as Map<String, dynamic>;
        final address = (json['address'] as Map<String, dynamic>?) ?? {};

        final building = address['building'] ??
            address['residential'] ??
            address['commercial'] ??
            address['amenity'];
        final road = address['road'] ?? address['pedestrian'];
        final neighbourhood = address['neighbourhood'] ?? address['suburb'];
        final city = address['city'] ?? address['town'] ?? address['county'] ?? 'Surat';
        final state = address['state'] ?? 'Gujarat';
        final postcode = address['postcode'] ?? '395009';

        final shortTitle = building ?? road ?? neighbourhood ?? city;
        final areaTitle = neighbourhood != null ? '$shortTitle, $neighbourhood, $city' : '$shortTitle, $city';

        final parts = [
          if (building != null) building,
          if (road != null) road,
          if (neighbourhood != null && neighbourhood != building) neighbourhood,
          city,
          state,
          postcode,
        ];

        return LocationModel(
          id: 'rev_${lat.toStringAsFixed(4)}_${lng.toStringAsFixed(4)}',
          title: areaTitle,
          shortName: shortTitle,
          fullAddress: parts.join(', '),
          tag: 'Exact Pin Location',
          latitude: lat,
          longitude: lng,
          isRecent: true,
        );
      }
    } catch (_) {
      // Offline fallback: handled by fastLocalReverse
    }
    return null;
  }

  /// Fast Mathematical Reverse Geocoder (0ms response, runs at 60fps while dragging).
  static LocationModel fastLocalReverse(double lat, double lng) {
    // Check if within Mota Varachha zone
    final isMotaVarachha = (lat >= 21.230 && lat <= 21.255 && lng >= 72.870 && lng <= 72.900);
    
    // Distance to Bhavani Heights
    final distToBhavani = (math.sqrt(
      math.pow(21.2425 - lat, 2) + math.pow(72.8856 - lng, 2),
    ) * 111000).round();

    if (distToBhavani < 75) {
      return const LocationModel(
        id: 'bhavani_heights_mota_varachha',
        title: 'Bhavani Heights',
        shortName: 'Bhavani Heights',
        fullAddress: 'Mota Varachha,Surat',
        tag: 'Bhavani Heights',
        latitude: 21.2425,
        longitude: 72.8856,
        isRecent: true,
      );
    }

    if (isMotaVarachha) {
      LocationModel closest = defaultLocations[0];
      double minDistance = double.infinity;

      for (final loc in defaultLocations) {
        final d = math.sqrt(
          math.pow(loc.latitude - lat, 2) + math.pow(loc.longitude - lng, 2),
        );
        if (d < minDistance) {
          minDistance = d;
          closest = loc;
        }
      }

      final dMeters = (minDistance * 111000).round();
      if (dMeters < 60 && closest.id != 'bhavani_heights_mota_varachha' && closest.id != 'mota_varachha_center') {
        return LocationModel(
          id: 'fast_${lat.toStringAsFixed(4)}_${lng.toStringAsFixed(4)}',
          title: closest.shortName,
          shortName: closest.shortName,
          fullAddress: 'Mota Varachha,Surat',
          tag: 'Exact Pin Location',
          latitude: lat,
          longitude: lng,
          isRecent: true,
        );
      }

      return LocationModel(
        id: 'fast_${lat.toStringAsFixed(4)}_${lng.toStringAsFixed(4)}',
        title: 'Mota Varachha',
        shortName: 'Mota Varachha',
        fullAddress: 'Surat',
        tag: 'Exact Pin Location',
        latitude: lat,
        longitude: lng,
        isRecent: true,
      );
    }

    LocationModel closest = defaultLocations[0];
    double minDistance = double.infinity;

    for (final loc in defaultLocations) {
      final d = math.sqrt(
        math.pow(loc.latitude - lat, 2) + math.pow(loc.longitude - lng, 2),
      );
      if (d < minDistance) {
        minDistance = d;
        closest = loc;
      }
    }

    // Rough conversion to meters (1 degree ~ 111km)
    final distanceMeters = (minDistance * 111000).round();

    if (distanceMeters < 80) {
      // Extremely close to landmark
      return closest.copyWith(latitude: lat, longitude: lng);
    } else if (distanceMeters < 600) {
      final dLat = lat - closest.latitude;
      final dLng = lng - closest.longitude;
      String direction = '';
      if (dLat > 0) direction += 'North';
      if (dLat < 0) direction += 'South';
      if (dLng > 0) direction += 'East';
      if (dLng < 0) direction += 'West';

      final desc = 'Near ${closest.shortName} (${distanceMeters}m $direction)';
      return LocationModel(
        id: 'fast_${lat.toStringAsFixed(4)}_${lng.toStringAsFixed(4)}',
        title: '${closest.shortName}, Surat',
        shortName: closest.shortName,
        fullAddress: '$desc, Surat, Gujarat',
        tag: 'Exact Pin Location',
        latitude: lat,
        longitude: lng,
        isRecent: true,
      );
    } else {
      final latStr = lat.toStringAsFixed(4);
      final lngStr = lng.toStringAsFixed(4);
      return LocationModel(
        id: 'fast_${latStr}_${lngStr}',
        title: 'Selected Pin Location',
        shortName: 'Pin ($latStr, $lngStr)',
        fullAddress: 'Lat: $latStr, Lng: $lngStr, Gujarat, India',
        tag: 'Exact Pin Location',
        latitude: lat,
        longitude: lng,
        isRecent: true,
      );
    }
  }
}
