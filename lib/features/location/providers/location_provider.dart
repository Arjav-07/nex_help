import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/location_model.dart';

/// Predefined saved addresses matching user's screenshots.
final List<LocationModel> initialSavedAddresses = [
  const LocationModel(
    id: 'saved_other_nari',
    title: 'Other',
    shortName: 'Other',
    fullAddress: 'Nari chokdi, Nari, Bhavnagar',
    tag: 'Other',
    saveAsType: 'Other',
    receiverPhone: '9723426161',
    latitude: 21.7852,
    longitude: 72.1075,
    isRecent: true,
  ),
  const LocationModel(
    id: 'saved_home_vijayraj',
    title: 'Home',
    shortName: 'Home',
    fullAddress: 'A-666 VIJAYRAJ NAGAR NEAR JEWELS CIRCLE BHAVNAGAR, Vijayrajnagar, Bhavnagar',
    tag: 'Home',
    saveAsType: 'Home',
    receiverPhone: '9723426161',
    latitude: 21.7584,
    longitude: 72.1388,
    isRecent: true,
  ),
  const LocationModel(
    id: 'saved_home_bhavani',
    title: 'Home',
    shortName: 'Home',
    fullAddress: 'Tower C-wing, 701-702, 7th floor, Bhavani Heights Near Mad Over grill, Bhavani Heights, Mota Varachha,Surat',
    tag: 'Home',
    saveAsType: 'Home',
    receiverPhone: '9723426161',
    latitude: 21.2425,
    longitude: 72.8856,
    isRecent: true,
  ),
];

const LocationModel bhavaniHeightsLocation = LocationModel(
  id: 'bhavani_heights_mota_varachha',
  title: 'Bhavani Heights',
  shortName: 'Bhavani Heights',
  fullAddress: 'Mota Varachha,Surat',
  tag: 'Bhavani Heights',
  latitude: 21.2425,
  longitude: 72.8856,
  isRecent: true,
);

const LocationModel adajanLocation = LocationModel(
  id: 'adajan_surat',
  title: 'Adajan, Surat',
  shortName: 'Adajan',
  fullAddress: 'Near LP Savani Circle, Adajan, Surat, Gujarat 395009',
  tag: 'Default Workspace Address',
  latitude: 21.1959,
  longitude: 72.7933,
  isRecent: true,
);

/// Predefined list of popular / landmark locations in Gujarat for instant geocoding.
final List<LocationModel> defaultLocations = [
  ...initialSavedAddresses,
  bhavaniHeightsLocation,
  adajanLocation,
  const LocationModel(
    id: 'vesu_surat',
    title: 'Vesu, Surat',
    shortName: 'Vesu',
    fullAddress: 'Near Someshwara Square, VIP Road, Vesu, Surat, Gujarat 395007',
    tag: 'Secondary Address',
    latitude: 21.1418,
    longitude: 72.7709,
    isRecent: true,
  ),
  const LocationModel(
    id: 'paldi_ahmedabad',
    title: 'Paldi, Ahmedabad',
    shortName: 'Paldi',
    fullAddress: 'Near Mahalaxmi Cross Roads, Paldi, Ahmedabad, Gujarat 380007',
    tag: 'Home Town Address',
    latitude: 23.0130,
    longitude: 72.5625,
    isRecent: true,
  ),
  const LocationModel(
    id: 'mad_over_grills_landmark',
    title: 'Mad Over Grills Barbecue, Mota Varachha, Surat',
    shortName: 'Mad Over Grills',
    fullAddress: 'Near Bhavani Heights, S.G. Road, Mota Varachha, Surat 394101',
    tag: 'Barbecue',
    latitude: 21.2428,
    longitude: 72.8845,
  ),
  const LocationModel(
    id: 'shivant_antilla_landmark',
    title: 'Shivant Antilla, Mota Varachha, Surat',
    shortName: 'Shivant antilla',
    fullAddress: 'Near S.G Rd, Mota Varachha, Surat 394101',
    tag: 'Apartment',
    latitude: 21.2420,
    longitude: 72.8868,
  ),
  const LocationModel(
    id: 'sundaram_residency_landmark',
    title: 'Sundaram Residency, Mota Varachha, Surat',
    shortName: 'Sundaram Residency',
    fullAddress: 'Opp. Bhavani Heights, Mota Varachha, Surat 394101',
    tag: 'Residential',
    latitude: 21.2408,
    longitude: 72.8858,
  ),
  const LocationModel(
    id: 'the_bluebell_landmark',
    title: 'The Bluebell, Mota Varachha, Surat',
    shortName: 'The Bluebell',
    fullAddress: 'Sarjan Rd, Mota Varachha, Surat 394101',
    tag: 'Commercial',
    latitude: 21.2406,
    longitude: 72.8848,
  ),
  const LocationModel(
    id: 'mota_varachha_center',
    title: 'Mota Varachha, Surat',
    shortName: 'Mota Varachha',
    fullAddress: 'Mota Varachha, Surat, Gujarat 394101',
    tag: 'Locality',
    latitude: 21.2420,
    longitude: 72.8850,
  ),
  const LocationModel(
    id: 'sarjan_road_landmark',
    title: 'Sarjan Road, Mota Varachha, Surat',
    shortName: 'Sarjan Rd',
    fullAddress: 'Sarjan Rd, Near Abc Circle, Mota Varachha, Surat 394101',
    tag: 'Road',
    latitude: 21.2400,
    longitude: 72.8850,
  ),
  const LocationModel(
    id: 'abc_circle_landmark',
    title: 'Abc Circle, Mota Varachha, Surat',
    shortName: 'Abc Circle',
    fullAddress: 'Abc Circle, S.G Rd & Sarjan Rd Crossing, Mota Varachha, Surat 394101',
    tag: 'Circle',
    latitude: 21.2398,
    longitude: 72.8862,
  ),
  const LocationModel(
    id: 'ghod_dod_surat',
    title: 'Ghod Dod Road, Surat',
    shortName: 'Ghod Dod Rd',
    fullAddress: 'Near Kakadiya Complex, Ghod Dod Rd, Athwa, Surat, Gujarat 395007',
    tag: 'Commercial Hub',
    latitude: 21.1738,
    longitude: 72.8028,
  ),
  const LocationModel(
    id: 'piplod_surat',
    title: 'Piplod, Surat',
    shortName: 'Piplod',
    fullAddress: 'Near VR Surat Mall, Dumas Road, Piplod, Surat, Gujarat 395007',
    tag: 'Retail District',
    latitude: 21.1542,
    longitude: 72.7663,
  ),
  const LocationModel(
    id: 'varachha_surat',
    title: 'Varachha, Surat',
    shortName: 'Varachha',
    fullAddress: 'Near Mini Bazar, Varachha Main Rd, Surat, Gujarat 395006',
    tag: 'Market Area',
    latitude: 21.2185,
    longitude: 72.8624,
  ),
  const LocationModel(
    id: 'katargam_surat',
    title: 'Katargam, Surat',
    shortName: 'Katargam',
    fullAddress: 'Near Gajera Circle, Katargam, Surat, Gujarat 395004',
    tag: 'Industrial Area',
    latitude: 21.2312,
    longitude: 72.8315,
  ),
];

/// Notifier managing the currently active location across the entire app.
class SelectedLocationNotifier extends StateNotifier<LocationModel> {
  SelectedLocationNotifier() : super(initialSavedAddresses[2]); // Default: Bhavani Heights Home

  void setLocation(LocationModel location) {
    state = location;
  }

  void updateFromCoordinates({
    required String title,
    required String shortName,
    required String fullAddress,
    required double latitude,
    required double longitude,
  }) {
    state = LocationModel(
      id: 'custom_${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      shortName: shortName,
      fullAddress: fullAddress,
      latitude: latitude,
      longitude: longitude,
      tag: 'Pinned on Map',
      isRecent: true,
    );
  }
}

/// Provider for the active selected location.
final selectedLocationProvider =
    StateNotifierProvider<SelectedLocationNotifier, LocationModel>((ref) {
  return SelectedLocationNotifier();
});

/// Notifier managing user's stored/saved addresses.
class SavedAddressesNotifier extends StateNotifier<List<LocationModel>> {
  SavedAddressesNotifier() : super(initialSavedAddresses);

  void addAddress(LocationModel address) {
    // Put newly added address at top, remove duplicate id if present
    state = [address, ...state.where((a) => a.id != address.id)];
  }

  void removeAddress(String id) {
    state = state.where((a) => a.id != id).toList();
  }
}

/// Provider for saved addresses list shown in "Your saved addresses".
final savedAddressesProvider =
    StateNotifierProvider<SavedAddressesNotifier, List<LocationModel>>((ref) {
  return SavedAddressesNotifier();
});

/// Notifier managing recent locations list.
class RecentLocationsNotifier extends StateNotifier<List<LocationModel>> {
  RecentLocationsNotifier()
      : super(initialSavedAddresses);

  void addLocation(LocationModel location) {
    final existingIndex = state.indexWhere((l) => l.id == location.id);
    if (existingIndex != -1) {
      final updated = List<LocationModel>.from(state);
      final item = updated.removeAt(existingIndex);
      state = [item, ...updated];
    } else {
      state = [location.copyWith(isRecent: true), ...state.take(5)];
    }
  }
}

/// Provider for recent locations.
final recentLocationsProvider =
    StateNotifierProvider<RecentLocationsNotifier, List<LocationModel>>((ref) {
  return RecentLocationsNotifier();
});
