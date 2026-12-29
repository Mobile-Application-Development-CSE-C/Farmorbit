import 'package:flutter/material.dart';

class MachineryModel {
  const MachineryModel({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.pricePerDay,
    required this.location,
    required this.availability,
    this.ownerId = '',
    this.ownerName = '',
    this.ownerLocation = '',
    this.maintenanceStatus = 'operational',
    this.serviceNotes = '',
    this.lastServicedAt,
    this.latitude,
    this.longitude,
    this.locationAccuracy,
    this.locationUpdatedAt,
    this.distanceKm,
    this.locationAvailable = false,
  });

  final String id;
  final String name;
  final String category;
  final String description;
  final double pricePerDay;
  final String location;
  final bool availability;
  final String ownerId;
  final String ownerName;
  final String ownerLocation;
  final String maintenanceStatus;
  final String serviceNotes;
  final DateTime? lastServicedAt;
  final double? latitude;
  final double? longitude;
  final double? locationAccuracy;
  final DateTime? locationUpdatedAt;
  final double? distanceKm;
  final bool locationAvailable;

  bool get hasValidCoordinates =>
      latitude != null &&
      longitude != null &&
      latitude!.isFinite &&
      longitude!.isFinite &&
      latitude! >= -90 &&
      latitude! <= 90 &&
      longitude! >= -180 &&
      longitude! <= 180;

  String get coordinatesText => hasValidCoordinates
      ? '${latitude!.toStringAsFixed(5)}, ${longitude!.toStringAsFixed(5)}'
      : 'Location unavailable';

  IconData get icon => iconForCategory(category);

  factory MachineryModel.fromJson(Map<String, dynamic> json) {
    final owner = json['ownerId'];
    final ownerIdValue = owner is Map
        ? (owner['id'] ?? owner['_id'] ?? '').toString()
        : (owner ?? '').toString();
    final ownerNameValue =
        owner is Map ? (owner['fullName'] ?? '').toString() : '';
    final ownerLocationValue =
        owner is Map ? (owner['location'] ?? '').toString() : '';

    final coords = json['coordinates'] is Map ? json['coordinates'] as Map : null;
    final lat = (coords?['latitude'] as num?)?.toDouble();
    final lng = (coords?['longitude'] as num?)?.toDouble();
    final acc = (coords?['accuracy'] as num?)?.toDouble();
    final locUpdated = coords?['updatedAt'] != null
        ? DateTime.tryParse(coords!['updatedAt'].toString())
        : null;
    final validCoords = lat != null &&
        lng != null &&
        lat.isFinite &&
        lng.isFinite &&
        lat >= -90 &&
        lat <= 90 &&
        lng >= -180 &&
        lng <= 180;

    return MachineryModel(
      id: (json['id'] ?? json['_id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      category: (json['category'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      pricePerDay: (json['pricePerDay'] as num?)?.toDouble() ?? 0,
      location: (json['location'] ?? '').toString(),
      availability: json['availability'] == true,
      ownerId: ownerIdValue,
      ownerName: ownerNameValue,
      ownerLocation: ownerLocationValue,
      maintenanceStatus:
          (json['maintenanceStatus'] ?? 'operational').toString(),
      serviceNotes: (json['serviceNotes'] ?? '').toString(),
      lastServicedAt: json['lastServicedAt'] != null
          ? DateTime.tryParse(json['lastServicedAt'].toString())
          : null,
      latitude: validCoords ? lat : null,
      longitude: validCoords ? lng : null,
      locationAccuracy: acc,
      locationUpdatedAt: locUpdated,
      distanceKm: (json['distanceKm'] as num?)?.toDouble(),
      locationAvailable: json['locationAvailable'] == true || validCoords,
    );
  }

  Map<String, dynamic> toCardMap() => {
        'id': id,
        'name': name,
        'category': category,
        'detail': description.isEmpty ? location : description,
        'description': description,
        'location': location,
        'price': '₹${pricePerDay.toStringAsFixed(0)} / day',
        'pricePerDay': pricePerDay,
        'availability': availability,
        'ownerId': ownerId,
        'ownerName': ownerName,
        'ownerLocation': ownerLocation,
        'maintenanceStatus': maintenanceStatus,
        'latitude': latitude,
        'longitude': longitude,
        'distanceKm': distanceKm,
        'locationAvailable': hasValidCoordinates,
        'icon': iconForCategory(category),
      };

  static IconData iconForCategory(String category) {
    final normalized = category.toLowerCase();
    if (normalized.contains('harvest')) return Icons.precision_manufacturing;
    if (normalized.contains('tillage') || normalized.contains('rotavator')) {
      return Icons.settings;
    }
    if (normalized.contains('spray')) return Icons.water_drop_outlined;
    return Icons.agriculture;
  }

  static String maintenanceLabel(String status) {
    switch (status) {
      case 'maintenance_due':
        return 'Maintenance Due';
      case 'under_repair':
        return 'Under Repair';
      default:
        return 'Operational';
    }
  }
}
