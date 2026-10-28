/// Represents a geographic location in NexHelp with optional detailed address fields
/// matching Zomato, Swiggy, and Blinkit standards.
class LocationModel {
  const LocationModel({
    required this.id,
    required this.title,
    required this.shortName,
    required this.fullAddress,
    this.tag,
    required this.latitude,
    required this.longitude,
    this.isRecent = false,
    this.houseFlatNo,
    this.apartmentRoad,
    this.landmark,
    this.saveAsType,
    this.receiverName,
    this.receiverPhone,
  });

  final String id;
  final String title;
  final String shortName;
  final String fullAddress;
  final String? tag;
  final double latitude;
  final double longitude;
  final bool isRecent;

  // Detailed address fields (Zomato / Swiggy / Blinkit)
  final String? houseFlatNo;
  final String? apartmentRoad;
  final String? landmark;
  final String? saveAsType; // 'Home', 'Work', 'Friends & Family', 'Other'
  final String? receiverName;
  final String? receiverPhone;

  LocationModel copyWith({
    String? id,
    String? title,
    String? shortName,
    String? fullAddress,
    String? tag,
    double? latitude,
    double? longitude,
    bool? isRecent,
    String? houseFlatNo,
    String? apartmentRoad,
    String? landmark,
    String? saveAsType,
    String? receiverName,
    String? receiverPhone,
  }) {
    return LocationModel(
      id: id ?? this.id,
      title: title ?? this.title,
      shortName: shortName ?? this.shortName,
      fullAddress: fullAddress ?? this.fullAddress,
      tag: tag ?? this.tag,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      isRecent: isRecent ?? this.isRecent,
      houseFlatNo: houseFlatNo ?? this.houseFlatNo,
      apartmentRoad: apartmentRoad ?? this.apartmentRoad,
      landmark: landmark ?? this.landmark,
      saveAsType: saveAsType ?? this.saveAsType,
      receiverName: receiverName ?? this.receiverName,
      receiverPhone: receiverPhone ?? this.receiverPhone,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LocationModel &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
