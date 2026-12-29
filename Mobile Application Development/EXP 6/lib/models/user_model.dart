class LocationCoords {
  const LocationCoords({
    this.latitude,
    this.longitude,
    this.accuracy,
    this.updatedAt,
    this.sharingActive = false,
  });

  final double? latitude;
  final double? longitude;
  final double? accuracy;
  final DateTime? updatedAt;
  final bool sharingActive;

  bool get isValid =>
      latitude != null &&
      longitude != null &&
      latitude!.isFinite &&
      longitude!.isFinite &&
      latitude! >= -90 &&
      latitude! <= 90 &&
      longitude! >= -180 &&
      longitude! <= 180;

  String get coordinatesText => isValid
      ? '${latitude!.toStringAsFixed(6)}, ${longitude!.toStringAsFixed(6)}'
      : 'Not set';

  factory LocationCoords.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const LocationCoords();
    return LocationCoords(
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      accuracy: (json['accuracy'] as num?)?.toDouble(),
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'].toString())
          : null,
      sharingActive: json['sharingActive'] == true,
    );
  }

  Map<String, dynamic> toJson() => {
        'latitude': latitude,
        'longitude': longitude,
        'accuracy': accuracy,
        if (updatedAt != null) 'updatedAt': updatedAt!.toIso8601String(),
        'sharingActive': sharingActive,
      };
}

class UserModel {
  const UserModel({
    required this.id,
    required this.fullName,
    required this.email,
    required this.role,
    this.phoneNumber = '',
    this.location = '',
    this.locationCoords = const LocationCoords(),
    this.createdAt,
  });

  final String id;
  final String fullName;
  final String email;
  final String role;
  final String phoneNumber;
  final String location;
  final LocationCoords locationCoords;
  final DateTime? createdAt;

  bool get isFarmer => role == 'farmer';
  bool get isOwner => role == 'owner';

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        id: (json['id'] ?? json['_id'] ?? '').toString(),
        fullName: (json['fullName'] ?? '').toString(),
        email: (json['email'] ?? '').toString(),
        role: (json['role'] ?? '').toString(),
        phoneNumber: (json['phoneNumber'] ?? '').toString(),
        location: (json['location'] ?? '').toString(),
        locationCoords: json['locationCoords'] is Map<String, dynamic>
            ? LocationCoords.fromJson(
                json['locationCoords'] as Map<String, dynamic>)
            : const LocationCoords(),
        createdAt: json['createdAt'] != null
            ? DateTime.tryParse(json['createdAt'].toString())
            : null,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'fullName': fullName,
        'email': email,
        'role': role,
        'phoneNumber': phoneNumber,
        'location': location,
        'locationCoords': locationCoords.toJson(),
        if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
      };
}
