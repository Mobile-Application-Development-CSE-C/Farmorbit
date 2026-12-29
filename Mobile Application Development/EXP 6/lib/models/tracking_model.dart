import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

class DeliveryStatusMeta {
  const DeliveryStatusMeta({
    required this.key,
    required this.label,
    required this.shortLabel,
    required this.icon,
    required this.color,
  });

  final String key;
  final String label;
  final String shortLabel;
  final IconData icon;
  final Color color;

  static const List<DeliveryStatusMeta> steps = [
    DeliveryStatusMeta(
      key: 'booking_confirmed',
      label: 'Booking Confirmed',
      shortLabel: 'Confirmed',
      icon: Icons.check_circle_outline,
      color: Color(0xFF245C3A),
    ),
    DeliveryStatusMeta(
      key: 'machinery_preparation',
      label: 'Machinery Preparation',
      shortLabel: 'Preparing',
      icon: Icons.build_outlined,
      color: Color(0xFF3E6B48),
    ),
    DeliveryStatusMeta(
      key: 'dispatched',
      label: 'Dispatched',
      shortLabel: 'Dispatched',
      icon: Icons.local_shipping_outlined,
      color: Color(0xFFC5851E),
    ),
    DeliveryStatusMeta(
      key: 'on_the_way',
      label: 'On the Way',
      shortLabel: 'En Route',
      icon: Icons.navigation_outlined,
      color: Color(0xFFD98A16),
    ),
    DeliveryStatusMeta(
      key: 'approaching_destination',
      label: 'Approaching Destination',
      shortLabel: 'Approaching',
      icon: Icons.near_me_outlined,
      color: Color(0xFF1E6F9F),
    ),
    DeliveryStatusMeta(
      key: 'arrived_at_farm',
      label: 'Arrived at Farm',
      shortLabel: 'Arrived',
      icon: Icons.location_on_outlined,
      color: Color(0xFF2E7D32),
    ),
    DeliveryStatusMeta(
      key: 'delivery_completed',
      label: 'Delivery Completed',
      shortLabel: 'Completed',
      icon: Icons.verified_outlined,
      color: Color(0xFF183D2A),
    ),
  ];

  static DeliveryStatusMeta forKey(String key) {
    return steps.firstWhere(
      (s) => s.key == key,
      orElse: () => steps.first,
    );
  }

  static int indexForKey(String key) {
    final idx = steps.indexWhere((s) => s.key == key);
    return idx < 0 ? 0 : idx;
  }
}

class TrackingHistoryStep {
  const TrackingHistoryStep({
    required this.status,
    required this.updatedAt,
    required this.note,
  });

  final String status;
  final DateTime updatedAt;
  final String note;

  factory TrackingHistoryStep.fromJson(Map<String, dynamic> json) =>
      TrackingHistoryStep(
        status: (json['status'] ?? 'booking_confirmed').toString(),
        updatedAt: DateTime.tryParse((json['updatedAt'] ?? '').toString()) ??
            DateTime.now(),
        note: (json['note'] ?? '').toString(),
      );
}

class DeliveryTrackingModel {
  const DeliveryTrackingModel({
    required this.id,
    required this.bookingId,
    required this.machineryName,
    required this.machineryLocation,
    required this.farmerName,
    required this.bookingStatus,
    required this.deliveryStatus,
    required this.allowedNextStatuses,
    required this.sharingActive,
    required this.isStale,
    this.pickupLatitude,
    this.pickupLongitude,
    this.destinationLatitude,
    this.destinationLongitude,
    this.currentLatitude,
    this.currentLongitude,
    this.currentAccuracy,
    this.straightLineRemainingKm,
    this.dispatchedAt,
    this.arrivedAt,
    this.completedAt,
    this.lastUpdatedAt,
    this.statusHistory = const [],
  });

  final String id;
  final String bookingId;
  final String machineryName;
  final String machineryLocation;
  final String farmerName;
  final String bookingStatus;
  final String deliveryStatus;
  final List<String> allowedNextStatuses;
  final bool sharingActive;
  final bool isStale;
  final double? pickupLatitude;
  final double? pickupLongitude;
  final double? destinationLatitude;
  final double? destinationLongitude;
  final double? currentLatitude;
  final double? currentLongitude;
  final double? currentAccuracy;
  final double? straightLineRemainingKm;
  final DateTime? dispatchedAt;
  final DateTime? arrivedAt;
  final DateTime? completedAt;
  final DateTime? lastUpdatedAt;
  final List<TrackingHistoryStep> statusHistory;

  bool get hasPickup => pickupLatitude != null && pickupLongitude != null;
  bool get hasDestination =>
      destinationLatitude != null && destinationLongitude != null;
  bool get hasCurrent => currentLatitude != null && currentLongitude != null;

  LatLng? get pickupPoint =>
      hasPickup ? LatLng(pickupLatitude!, pickupLongitude!) : null;
  LatLng? get destinationPoint =>
      hasDestination ? LatLng(destinationLatitude!, destinationLongitude!) : null;
  LatLng? get currentPoint =>
      hasCurrent ? LatLng(currentLatitude!, currentLongitude!) : null;

  DeliveryStatusMeta get statusMeta => DeliveryStatusMeta.forKey(deliveryStatus);

  factory DeliveryTrackingModel.fromJson(Map<String, dynamic> json) {
    final historyRaw = json['statusHistory'];
    final allowedRaw = json['allowedNextStatuses'];
    return DeliveryTrackingModel(
      id: (json['id'] ?? json['_id'] ?? '').toString(),
      bookingId: (json['bookingId'] ?? '').toString(),
      machineryName: (json['machineryName'] ?? 'Machinery').toString(),
      machineryLocation: (json['machineryLocation'] ?? '').toString(),
      farmerName: (json['farmerName'] ?? 'Farmer').toString(),
      bookingStatus: (json['bookingStatus'] ?? 'confirmed').toString(),
      deliveryStatus: (json['deliveryStatus'] ?? 'booking_confirmed').toString(),
      allowedNextStatuses: allowedRaw is List
          ? allowedRaw.map((e) => e.toString()).toList()
          : const [],
      sharingActive: json['sharingActive'] == true,
      isStale: json['isStale'] == true,
      pickupLatitude: (json['pickupLatitude'] as num?)?.toDouble(),
      pickupLongitude: (json['pickupLongitude'] as num?)?.toDouble(),
      destinationLatitude: (json['destinationLatitude'] as num?)?.toDouble(),
      destinationLongitude: (json['destinationLongitude'] as num?)?.toDouble(),
      currentLatitude: (json['currentLatitude'] as num?)?.toDouble(),
      currentLongitude: (json['currentLongitude'] as num?)?.toDouble(),
      currentAccuracy: (json['currentAccuracy'] as num?)?.toDouble(),
      straightLineRemainingKm:
          (json['straightLineRemainingKm'] as num?)?.toDouble(),
      dispatchedAt: json['dispatchedAt'] != null
          ? DateTime.tryParse(json['dispatchedAt'].toString())
          : null,
      arrivedAt: json['arrivedAt'] != null
          ? DateTime.tryParse(json['arrivedAt'].toString())
          : null,
      completedAt: json['completedAt'] != null
          ? DateTime.tryParse(json['completedAt'].toString())
          : null,
      lastUpdatedAt: json['lastUpdatedAt'] != null
          ? DateTime.tryParse(json['lastUpdatedAt'].toString())
          : null,
      statusHistory: historyRaw is List
          ? historyRaw
              .whereType<Map<String, dynamic>>()
              .map(TrackingHistoryStep.fromJson)
              .toList()
          : const [],
    );
  }
}

class RouteResult {
  const RouteResult({
    this.distanceKm,
    this.durationMinutes,
    this.polyline = const [],
    this.errorMessage,
  });

  final double? distanceKm;
  final double? durationMinutes;
  final List<LatLng> polyline;
  final String? errorMessage;

  bool get isSuccess =>
      errorMessage == null && distanceKm != null && durationMinutes != null;

  String get formattedDuration {
    final mins = durationMinutes;
    if (mins == null) return 'Unavailable';
    if (mins < 1) return '< 1 min';
    if (mins < 60) return '${mins.round()} min';
    final hours = mins ~/ 60;
    final rem = (mins % 60).round();
    return rem == 0 ? '${hours}h' : '${hours}h ${rem}m';
  }
}
