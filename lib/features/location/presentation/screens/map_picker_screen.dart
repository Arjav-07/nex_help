import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:consumer_app/features/location/models/location_model.dart';
import 'package:consumer_app/features/location/providers/location_provider.dart';
import 'package:consumer_app/features/location/services/geocoding_service.dart';
import 'package:consumer_app/features/location/presentation/widgets/detailed_address_sheet.dart';

/// Pixel-perfect Google Maps Location Picker with sleek floating search bar.
/// Features:
/// - Real-time Google Map tile streaming
/// - Instant reverse geocoding on every frame as pin moves
/// - Accurate Bhavani Heights geofenced polygon and GPS cone
/// - Exact black teardrop pin with white cutout & blue base halo
/// - Dynamic tooltips ("Bhavani Heights" pill vs "Your order will be delivered here")
/// - "Go to current location" quick action pill
/// - Bottom sheet with "Delivering your order to", distance alert, and "Confirm location ▶"
/// - Opens Zomato / Swiggy / Blinkit detailed address form
class MapPickerScreen extends ConsumerStatefulWidget {
  const MapPickerScreen({super.key, this.initialLocation});

  final LocationModel? initialLocation;

  @override
  ConsumerState<MapPickerScreen> createState() => _MapPickerScreenState();
}

class _MapPickerScreenState extends ConsumerState<MapPickerScreen>
    with SingleTickerProviderStateMixin {
  // Bhavani Heights base coordinates
  static const double currentGpsLat = 21.2425;
  static const double currentGpsLng = 72.8856;

  late double _centerLat;
  late double _centerLng;
  int _zoom = 16;
  double _zoomDouble = 16.0;
  double _baseScale = 1.0;
  bool _isDragging = false;
  Offset _panOffset = Offset.zero;

  final TextEditingController _searchCtrl = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  List<LocationModel> _searchResults = [];
  bool _showSuggestions = false;
  bool _isSearching = false;
  Timer? _searchDebounce;
  Timer? _reverseGeocodeDebounce;

  late LocationModel _currentLocation;

  @override
  void initState() {
    super.initState();
    final init = widget.initialLocation ?? bhavaniHeightsLocation;
    _currentLocation = init;
    _centerLat = init.latitude;
    _centerLng = init.longitude;

    _searchCtrl.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _reverseGeocodeDebounce?.cancel();
    _searchCtrl.removeListener(_onSearchChanged);
    _searchCtrl.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  // ── Mercator Math Helpers ──────────────────────────────────────────────────

  static math.Point<double> latLngToPixel(double lat, double lng, int zoom) {
    final n = math.pow(2.0, zoom).toDouble();
    final x = ((lng + 180.0) / 360.0) * n * 256.0;
    final latRad = math.max(-85.0, math.min(85.0, lat)) * math.pi / 180.0;
    final y = (1.0 - math.log(math.tan(latRad) + 1.0 / math.cos(latRad)) / math.pi) /
        2.0 *
        n *
        256.0;
    return math.Point(x, y);
  }

  static math.Point<double> pixelToLatLng(double px, double py, int zoom) {
    final n = math.pow(2.0, zoom).toDouble();
    final lng = (px / (n * 256.0)) * 360.0 - 180.0;
    final yNorm = py / (n * 256.0);
    final u = math.pi * (1.0 - 2.0 * yNorm);
    final latRad = 2.0 * math.atan(math.exp(u)) - (math.pi / 2.0);
    final lat = latRad * 180.0 / math.pi;
    return math.Point(lat, lng);
  }

  int _getDistanceFromGps(double lat, double lng) {
    final d = math.sqrt(
      math.pow(currentGpsLat - lat, 2) + math.pow(currentGpsLng - lng, 2),
    );
    return (d * 111000).round();
  }

  // ── Search Handling ────────────────────────────────────────────────────────

  void _onSearchChanged() {
    final q = _searchCtrl.text.trim();
    _searchDebounce?.cancel();

    if (q.isEmpty) {
      setState(() {
        _searchResults = [];
        _showSuggestions = false;
        _isSearching = false;
      });
      return;
    }

    // 1. Instant local results
    final instant = defaultLocations.where((l) =>
        l.title.toLowerCase().contains(q.toLowerCase()) ||
        l.shortName.toLowerCase().contains(q.toLowerCase()) ||
        l.fullAddress.toLowerCase().contains(q.toLowerCase())).toList();

    setState(() {
      _searchResults = instant;
      _showSuggestions = true;
      _isSearching = true;
    });

    // 2. Debounced online search
    _searchDebounce = Timer(const Duration(milliseconds: 280), () async {
      final online = await GeocodingService.search(
        q,
        proximityLat: _centerLat,
        proximityLng: _centerLng,
      );
      if (!mounted || _searchCtrl.text.trim() != q) return;

      setState(() {
        _searchResults = online;
        _isSearching = false;
        _showSuggestions = online.isNotEmpty;
      });
    });
  }

  void _onSearchSubmitted(String query) {
    _searchFocusNode.unfocus();
    final q = query.trim();
    if (q.isEmpty) return;

    if (_searchResults.isNotEmpty) {
      _flyToLocation(_searchResults.first);
    }
  }

  void _flyToLocation(LocationModel loc) {
    _searchFocusNode.unfocus();
    HapticFeedback.mediumImpact();
    setState(() {
      _currentLocation = loc;
      _centerLat = loc.latitude;
      _centerLng = loc.longitude;
      _panOffset = Offset.zero;
      _searchCtrl.text = loc.shortName;
      _showSuggestions = false;
    });
  }

  void _goToCurrentLocation() {
    HapticFeedback.mediumImpact();
    setState(() {
      _centerLat = currentGpsLat;
      _centerLng = currentGpsLng;
      _panOffset = Offset.zero;
      _currentLocation = bhavaniHeightsLocation;
      _searchCtrl.clear();
      _showSuggestions = false;
    });
  }

  // ── Gestures: Multi-Touch Pinch to Zoom & Smooth Drag ──────────────────────

  void _onScaleStart(ScaleStartDetails details) {
    _baseScale = 1.0;
    setState(() => _isDragging = true);
  }

  void _onScaleUpdate(ScaleUpdateDetails details) {
    if (details.scale != 1.0) {
      final deltaScale = details.scale - _baseScale;
      _baseScale = details.scale;
      final newZoom = (_zoomDouble + deltaScale * 1.5).clamp(13.0, 18.0);
      _zoomDouble = newZoom;
      final roundedZoom = newZoom.round();
      if (roundedZoom != _zoom) {
        setState(() => _zoom = roundedZoom);
      }
    }

    if (details.focalPointDelta != Offset.zero) {
      setState(() {
        _panOffset += details.focalPointDelta;
      });

      // 60FPS Continuous Frame Reverse Geocoding as Pin Moves!
      final centerPixel = latLngToPixel(_centerLat, _centerLng, _zoom);
      final currentPx = centerPixel.x - _panOffset.dx;
      final currentPy = centerPixel.y - _panOffset.dy;
      final currentLatLng = pixelToLatLng(currentPx, currentPy, _zoom);

      final fastLoc = GeocodingService.fastLocalReverse(
        currentLatLng.x,
        currentLatLng.y,
      );

      setState(() {
        _currentLocation = fastLoc;
      });

      _reverseGeocodeDebounce?.cancel();
      _reverseGeocodeDebounce =
          Timer(const Duration(milliseconds: 300), () async {
        final onlineLoc = await GeocodingService.reverseGeocode(
          currentLatLng.x,
          currentLatLng.y,
        );
        if (mounted && onlineLoc != null && _isDragging) {
          setState(() {
            _currentLocation = onlineLoc;
          });
        }
      });
    }
  }

  void _onScaleEnd(ScaleEndDetails details) {
    final centerPixel = latLngToPixel(_centerLat, _centerLng, _zoom);
    final newCenterPx = centerPixel.x - _panOffset.dx;
    final newCenterPy = centerPixel.y - _panOffset.dy;
    final newLatLng = pixelToLatLng(newCenterPx, newCenterPy, _zoom);

    setState(() {
      _centerLat = newLatLng.x;
      _centerLng = newLatLng.y;
      _panOffset = Offset.zero;
      _isDragging = false;
    });

    HapticFeedback.selectionClick();

    GeocodingService.reverseGeocode(_centerLat, _centerLng).then((resolved) {
      if (mounted && resolved != null) {
        setState(() => _currentLocation = resolved);
      }
    });
  }

  void _confirmAndProceed() async {
    HapticFeedback.heavyImpact();

    // Launch Zomato / Swiggy / Blinkit style Detailed Address Form
    final detailed = await DetailedAddressSheet.show(
      context,
      pinnedLocation: _currentLocation,
    );

    if (detailed != null && mounted) {
      Navigator.of(context).pop(detailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final distanceAway = _getDistanceFromGps(_centerLat, _centerLng);
    final isAtBhavani = distanceAway <= 75;

    return Scaffold(
      backgroundColor: const Color(0xFFF3F1E7),
      body: Stack(
        children: [
          // ── 1. Google Map Tile Engine with Polygon & GPS Pulse ─────────────
          GestureDetector(
            onScaleStart: _onScaleStart,
            onScaleUpdate: _onScaleUpdate,
            onScaleEnd: _onScaleEnd,
            onDoubleTap: () {
              if (_zoom < 18) {
                HapticFeedback.selectionClick();
                setState(() {
                  _zoom++;
                  _zoomDouble = _zoom.toDouble();
                });
              }
            },
            child: SizedBox.expand(
              child: _BlinkitMapTileLayer(
                screenSize: screenSize,
                centerLat: _centerLat,
                centerLng: _centerLng,
                zoom: _zoom,
                panOffset: _panOffset,
              ),
            ),
          ),

          // ── 2. Centered Pin Marker & Dynamic Tooltip ───────────────────────
          Center(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 40),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 140),
                curve: Curves.easeOutCubic,
                transform: Matrix4.translationValues(
                  0,
                  _isDragging ? -14 : 0,
                  0,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Tooltip A: When moved away (> 75m) -> Dark Tooltip Bubble
                    if (!isAtBhavani) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1E242B),
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.25),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            Text(
                              'Your order will be delivered here',
                              style: TextStyle(
                                fontFamily: 'SFPro',
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Move pin to your exact location',
                              style: TextStyle(
                                fontFamily: 'SFPro',
                                fontSize: 10,
                                fontWeight: FontWeight.w400,
                                color: Color(0xFFCBD5E1),
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Tooltip down arrow pointer
                      CustomPaint(
                        size: const Size(12, 6),
                        painter: _TrianglePointerPainter(
                          color: const Color(0xFF1E242B),
                        ),
                      ),
                      const SizedBox(height: 4),
                    ],

                    // Black Teardrop Pin Marker with White Center Cutout
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        const Icon(
                          Icons.location_on,
                          size: 48,
                          color: Color(0xFF1F2937), // Dark Black Pin
                        ),
                        Positioned(
                          top: 11,
                          child: Container(
                            width: 13,
                            height: 13,
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      ],
                    ),

                    // Blue Ground Base Halo
                    Container(
                      width: 14,
                      height: 6,
                      decoration: BoxDecoration(
                        color: const Color(0xFF2563EB).withOpacity(0.9),
                        borderRadius: BorderRadius.circular(6),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF2563EB).withOpacity(0.5),
                            blurRadius: 6,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                    ),

                    // Tooltip B: When at Bhavani Heights -> Blue Outlined Pill
                    if (isAtBhavani) ...[
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: const Color(0xFF2563EB),
                            width: 1.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.08),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: const Text(
                          'Bhavani Heights',
                          style: TextStyle(
                            fontFamily: 'SFPro',
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF2563EB),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),

          // ── 3. Top Bar: Floating Back Button & Search Bar Pill ──────────────
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      // Circular Back Button matching design
                      GestureDetector(
                        onTap: () {
                          HapticFeedback.lightImpact();
                          Navigator.of(context).pop();
                        },
                        child: Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFFFFF),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: const Color(0xFFEBE7E0),
                              width: 1.2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.06),
                                blurRadius: 10,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: const Center(
                            child: Icon(
                              Icons.arrow_back_ios_new_rounded,
                              color: Color(0xFF141C2F),
                              size: 18,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),

                      // Floating Search Pill: Search area, city or locality
                      Expanded(
                        child: Container(
                          height: 50,
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFFFFF),
                            borderRadius: BorderRadius.circular(25),
                            border: Border.all(
                              color: const Color(0xFFEBE7E0),
                              width: 1.2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.06),
                                blurRadius: 10,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          child: Row(
                            children: [
                              GestureDetector(
                                onTap: () {
                                  if (_searchCtrl.text.isNotEmpty) {
                                    _searchCtrl.clear();
                                  } else {
                                    _searchFocusNode.unfocus();
                                  }
                                },
                                child: SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: Image.asset(
                                    'assets/icons/service/explore.png',
                                    width: 22,
                                    height: 22,
                                    fit: BoxFit.contain,
                                    errorBuilder: (_, __, ___) => Image.asset(
                                      'assets/icons/explore.png',
                                      width: 22,
                                      height: 22,
                                      fit: BoxFit.contain,
                                      errorBuilder: (_, __, ___) => const Icon(
                                        Icons.cancel_outlined,
                                        color: Color(0xFF8C8880),
                                        size: 22,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: TextField(
                                  controller: _searchCtrl,
                                  focusNode: _searchFocusNode,
                                  textInputAction: TextInputAction.search,
                                  onSubmitted: _onSearchSubmitted,
                                  style: const TextStyle(
                                    fontFamily: 'SFPro',
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w500,
                                    color: Color(0xFF141C2F),
                                  ),
                                  decoration: const InputDecoration(
                                    hintText: 'Search area, city or locality',
                                    hintStyle: TextStyle(
                                      fontFamily: 'SFPro',
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w400,
                                      color: Color(0xFF8C8880),
                                    ),
                                    filled: false,
                                    fillColor: Colors.transparent,
                                    border: InputBorder.none,
                                    enabledBorder: InputBorder.none,
                                    focusedBorder: InputBorder.none,
                                    isDense: true,
                                    contentPadding: EdgeInsets.zero,
                                  ),
                                ),
                              ),
                              if (_isSearching)
                                const Padding(
                                  padding: EdgeInsets.only(left: 6),
                                  child: SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Color(0xFF0256F7),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),

                  // Autocomplete dropdown
                  if (_showSuggestions)
                    Container(
                      margin: const EdgeInsets.only(top: 8),
                      constraints: BoxConstraints(
                        maxHeight: screenSize.height * 0.40,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.18),
                            blurRadius: 20,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: ListView.separated(
                          shrinkWrap: true,
                          padding: EdgeInsets.zero,
                          itemCount: _searchResults.length,
                          separatorBuilder: (_, __) => const Divider(
                            height: 1,
                            thickness: 1,
                            color: Color(0xFFF1F5F9),
                          ),
                          itemBuilder: (ctx, idx) {
                            final loc = _searchResults[idx];
                            return ListTile(
                              dense: true,
                              leading: const Icon(
                                Icons.location_on_outlined,
                                color: Color(0xFF0256F7),
                                size: 20,
                              ),
                              title: Text(
                                loc.title,
                                style: const TextStyle(
                                  fontFamily: 'SFPro',
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF1E293B),
                                ),
                              ),
                              subtitle: Text(
                                loc.fullAddress,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontFamily: 'SFPro',
                                  fontSize: 11,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                              onTap: () => _flyToLocation(loc),
                            );
                          },
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),

          // ── 4. Google Watermark ───────────────────────────────────────────
          Positioned(
            left: 16,
            bottom: 236,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.85),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Text('G', style: TextStyle(fontFamily: 'SFPro', fontWeight: FontWeight.w900, color: Color(0xFF4285F4), fontSize: 12)),
                  Text('o', style: TextStyle(fontFamily: 'SFPro', fontWeight: FontWeight.w900, color: Color(0xFFEA4335), fontSize: 12)),
                  Text('o', style: TextStyle(fontFamily: 'SFPro', fontWeight: FontWeight.w900, color: Color(0xFFFBBC05), fontSize: 12)),
                  Text('g', style: TextStyle(fontFamily: 'SFPro', fontWeight: FontWeight.w900, color: Color(0xFF4285F4), fontSize: 12)),
                  Text('l', style: TextStyle(fontFamily: 'SFPro', fontWeight: FontWeight.w900, color: Color(0xFF34A853), fontSize: 12)),
                  Text('e', style: TextStyle(fontFamily: 'SFPro', fontWeight: FontWeight.w900, color: Color(0xFFEA4335), fontSize: 12)),
                ],
              ),
            ),
          ),

          // ── 5. Floating "Go to current location" Button ────────────────────
          Positioned(
            left: 20,
            bottom: 216,
            child: GestureDetector(
              onTap: _goToCurrentLocation,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: const Color(0xFF0256F7),
                    width: 1.2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.10),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Icon(
                      Icons.my_location,
                      size: 16,
                      color: Color(0xFF0256F7),
                    ),
                    SizedBox(width: 6),
                    Text(
                      'Go to current location',
                      style: TextStyle(
                        fontFamily: 'SFPro',
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF0256F7),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // ── 6. Bottom Sheet (Matches Blinkit Screen 3 & 4) ─────────────────
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: EdgeInsets.fromLTRB(
                16,
                16,
                16,
                MediaQuery.paddingOf(context).bottom + 14,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F2EC),
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(28),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.18),
                    blurRadius: 24,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title: Delivering your order to
                  const Text(
                    '    Delivering your order to',
                    style: TextStyle(
                      fontFamily: 'SFPro',
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                  const SizedBox(height: 10),

                  // White Card with Pin, Address, and "Change" button
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.04),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            // Pin icon with blue base dot
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.location_on,
                                  size: 26,
                                  color: Color(0xFF1F2937),
                                ),
                                Container(
                                  width: 8,
                                  height: 3,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF2563EB),
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(width: 10),

                            // Address title & subtitle
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _currentLocation.shortName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontFamily: 'SFPro',
                                      fontSize: 15,
                                      fontWeight: FontWeight.w800,
                                      color: Color(0xFF0F172A),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    _currentLocation.fullAddress,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontFamily: 'SFPro',
                                      fontSize: 12,
                                      fontWeight: FontWeight.w400,
                                      color: Color(0xFF64748B),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // Green outline "Change" button
                            GestureDetector(
                              onTap: () {
                                _searchFocusNode.requestFocus();
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: const Color(0xFF0256F7),
                                    width: 1.2,
                                  ),
                                ),
                                child: const Text(
                                  'Change',
                                  style: TextStyle(
                                    fontFamily: 'SFPro',
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF0256F7),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),

                        // Distance notice if moved away from current location
                        if (!isAtBhavani) ...[
                          const SizedBox(height: 8),
                          Text(
                            'Pin location is ${distanceAway}m away from your current location',
                            style: const TextStyle(
                              fontFamily: 'SFPro',
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFFD97706),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Full-width Royal Blue Button: Confirm location ▶
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _confirmAndProceed,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0256F7),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(26),
                        ),
                        elevation: 0,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          Text(
                            'Confirm location',
                            style: TextStyle(
                              fontFamily: 'SFPro',
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.2,
                            ),
                          ),
                          SizedBox(width: 4),
                          Icon(Icons.arrow_right, size: 22),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Down triangle pointer for dark tooltip.
class _TrianglePointerPainter extends CustomPainter {
  const _TrianglePointerPainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width / 2, size.height)
      ..lineTo(size.width, 0)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Official Google Maps Tile Streaming Layer with Bhavani Heights polygon & GPS cone.
class _BlinkitMapTileLayer extends StatelessWidget {
  const _BlinkitMapTileLayer({
    required this.screenSize,
    required this.centerLat,
    required this.centerLng,
    required this.zoom,
    required this.panOffset,
  });

  final Size screenSize;
  final double centerLat;
  final double centerLng;
  final int zoom;
  final Offset panOffset;

  @override
  Widget build(BuildContext context) {
    final centerPixel = _MapPickerScreenState.latLngToPixel(
      centerLat,
      centerLng,
      zoom,
    );

    const tileSize = 256.0;
    final halfW = screenSize.width / 2;
    final halfH = screenSize.height / 2;

    final minPx = centerPixel.x - halfW - panOffset.dx;
    final maxPx = centerPixel.x + halfW - panOffset.dx;
    final minPy = centerPixel.y - halfH - panOffset.dy;
    final maxPy = centerPixel.y + halfH - panOffset.dy;

    final minTileX = (minPx / tileSize).floor();
    final maxTileX = (maxPx / tileSize).floor();
    final minTileY = (minPy / tileSize).floor();
    final maxTileY = (maxPy / tileSize).floor();

    final maxTileIdx = (math.pow(2.0, zoom) - 1).toInt();

    final tiles = <Widget>[];

    for (int tx = minTileX; tx <= maxTileX; tx++) {
      for (int ty = minTileY; ty <= maxTileY; ty++) {
        if (ty < 0 || ty > maxTileIdx) continue;
        final wrappedTx =
            ((tx % (maxTileIdx + 1)) + (maxTileIdx + 1)) % (maxTileIdx + 1);

        final tileScreenX =
            halfW + (tx * tileSize - centerPixel.x) + panOffset.dx;
        final tileScreenY =
            halfH + (ty * tileSize - centerPixel.y) + panOffset.dy;

        final serverNum = (wrappedTx + ty) % 4;
        final tileUrl =
            'https://mt$serverNum.google.com/vt/lyrs=m&x=$wrappedTx&y=$ty&z=$zoom';

        tiles.add(
          Positioned(
            left: tileScreenX,
            top: tileScreenY,
            width: tileSize,
            height: tileSize,
            child: Image.network(
              tileUrl,
              fit: BoxFit.cover,
              cacheWidth: 256,
              cacheHeight: 256,
              errorBuilder: (_, __, ___) => Container(
                color: const Color(0xFFF0EFE9),
                child: const Center(
                  child: Icon(
                    Icons.map_outlined,
                    size: 24,
                    color: Colors.black12,
                  ),
                ),
              ),
            ),
          ),
        );
      }
    }

    return Stack(
      children: [
        Container(color: const Color(0xFFF4F3F0)),
        ...tiles,

        // Custom Overlay Painter: Bhavani Heights building polygon & GPS pulse
        Positioned.fill(
          child: CustomPaint(
            painter: _BhavaniHeightsPolygonPainter(
              screenSize: screenSize,
              centerPixel: centerPixel,
              panOffset: panOffset,
              zoom: zoom,
            ),
          ),
        ),
      ],
    );
  }
}

/// Custom painter for Bhavani Heights building polygon & GPS pulse matching image 3.
class _BhavaniHeightsPolygonPainter extends CustomPainter {
  _BhavaniHeightsPolygonPainter({
    required this.screenSize,
    required this.centerPixel,
    required this.panOffset,
    required this.zoom,
  });

  final Size screenSize;
  final math.Point<double> centerPixel;
  final Offset panOffset;
  final int zoom;

  // Exact Bhavani Heights building polygon boundary points
  static final List<math.Point<double>> _bhavaniPolygonLatLng = [
    const math.Point(21.2435, 72.8850),
    const math.Point(21.2435, 72.8864),
    const math.Point(21.2415, 72.8865),
    const math.Point(21.2414, 72.8853),
    const math.Point(21.2423, 72.8849),
  ];

  Offset _latLngToScreen(double lat, double lng) {
    final px = _MapPickerScreenState.latLngToPixel(lat, lng, zoom);
    final halfW = screenSize.width / 2;
    final halfH = screenSize.height / 2;
    final screenX = halfW + (px.x - centerPixel.x) + panOffset.dx;
    final screenY = halfH + (px.y - centerPixel.y) + panOffset.dy;
    return Offset(screenX, screenY);
  }

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Draw Building Polygon
    final polyPath = Path();
    for (int i = 0; i < _bhavaniPolygonLatLng.length; i++) {
      final pt = _latLngToScreen(
        _bhavaniPolygonLatLng[i].x,
        _bhavaniPolygonLatLng[i].y,
      );
      if (i == 0) {
        polyPath.moveTo(pt.dx, pt.dy);
      } else {
        polyPath.lineTo(pt.dx, pt.dy);
      }
    }
    polyPath.close();

    // Fill with soft blue
    final fillPaint = Paint()
      ..color = const Color(0xFF3B82F6).withOpacity(0.18)
      ..style = PaintingStyle.fill;
    canvas.drawPath(polyPath, fillPaint);

    // Border with solid blue
    final strokePaint = Paint()
      ..color = const Color(0xFF3B82F6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    canvas.drawPath(polyPath, strokePaint);

    // 2. Draw GPS current location indicator at Bhavani Heights
    final gpsPos = _latLngToScreen(
      _MapPickerScreenState.currentGpsLat,
      _MapPickerScreenState.currentGpsLng,
    );

    // Outer translucent circle
    final outerPulsePaint = Paint()
      ..color = const Color(0xFF3B82F6).withOpacity(0.18)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(gpsPos, 28, outerPulsePaint);

    // Blue compass cone
    final conePath = Path()
      ..moveTo(gpsPos.dx, gpsPos.dy)
      ..lineTo(gpsPos.dx - 18, gpsPos.dy - 22)
      ..lineTo(gpsPos.dx + 4, gpsPos.dy - 26)
      ..close();
    final conePaint = Paint()
      ..color = const Color(0xFF2563EB).withOpacity(0.35)
      ..style = PaintingStyle.fill;
    canvas.drawPath(conePath, conePaint);

    // Inner blue circle with white center
    final dotPaint = Paint()..color = const Color(0xFF2563EB);
    canvas.drawCircle(gpsPos, 8, dotPaint);
    final innerWhitePaint = Paint()..color = Colors.white;
    canvas.drawCircle(gpsPos, 4, innerWhitePaint);
  }

  @override
  bool shouldRepaint(covariant _BhavaniHeightsPolygonPainter oldDelegate) {
    return oldDelegate.centerPixel != centerPixel ||
        oldDelegate.panOffset != panOffset ||
        oldDelegate.zoom != zoom;
  }
}
