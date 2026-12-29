import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

import '../models/user_model.dart';
import 'api_service.dart';
import 'auth_service.dart';

enum FarmLocationPermission {
  granted,
  denied,
  deniedForever,
  serviceDisabled,
}

class GpsReading {
  const GpsReading({
    required this.latitude,
    required this.longitude,
    required this.timestamp,
    required this.sourceLabel,
    this.accuracyMeters,
    this.altitudeMeters,
    this.speedMps,
    this.headingDegrees,
    this.isMocked = false,
  });

  final double latitude;
  final double longitude;
  final double? accuracyMeters;
  final double? altitudeMeters;
  final double? speedMps;
  final double? headingDegrees;
  final DateTime timestamp;
  final String sourceLabel;
  final bool isMocked;

  String get coordinatesText =>
      '${latitude.toStringAsFixed(6)}, ${longitude.toStringAsFixed(6)}';

  String get profileLocationText =>
      '${latitude.toStringAsFixed(4)}, ${longitude.toStringAsFixed(4)} (${kIsWeb ? 'Web Loc' : 'GPS'})';

  String get openStreetMapUrl =>
      'https://www.openstreetmap.org/?mlat=${latitude.toStringAsFixed(6)}&mlon=${longitude.toStringAsFixed(6)}#map=16/${latitude.toStringAsFixed(6)}/${longitude.toStringAsFixed(6)}';

  String get formattedTimestamp {
    final local = timestamp.toLocal();
    final y = local.year.toString().padLeft(4, '0');
    final m = local.month.toString().padLeft(2, '0');
    final d = local.day.toString().padLeft(2, '0');
    final hh = local.hour.toString().padLeft(2, '0');
    final mm = local.minute.toString().padLeft(2, '0');
    final ss = local.second.toString().padLeft(2, '0');
    return '$y-$m-$d $hh:$mm:$ss';
  }

  factory GpsReading.fromPosition(Position pos) {
    final speed = pos.speed;
    final alt = pos.altitude;
    final heading = pos.heading;
    final acc = pos.accuracy;
    return GpsReading(
      latitude: pos.latitude,
      longitude: pos.longitude,
      accuracyMeters: acc.isFinite && acc >= 0 ? acc : null,
      altitudeMeters: alt.isFinite && alt != 0 ? alt : null,
      speedMps: speed.isFinite && speed >= 0 ? speed : null,
      headingDegrees: heading.isFinite && heading >= 0 ? heading : null,
      timestamp: pos.timestamp,
      sourceLabel: kIsWeb
          ? 'Browser Geolocation API (Web — not raw GPS hardware)'
          : 'Device GPS Hardware (Android / Mobile)',
      isMocked: pos.isMocked,
    );
  }
}

class LocationFailure implements Exception {
  const LocationFailure(this.message, {this.permissionState});

  final String message;
  final FarmLocationPermission? permissionState;

  @override
  String toString() => message;
}

class LocationService {
  static String get platformSourceLabel => kIsWeb
      ? 'Browser Geolocation API (Chrome / Web)'
      : 'Device GPS Hardware (Android / Mobile)';

  static Future<FarmLocationPermission> checkStatus() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return FarmLocationPermission.serviceDisabled;

    final perm = await Geolocator.checkPermission();
    return _mapPermission(perm);
  }

  static Future<FarmLocationPermission> requestPermission() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return FarmLocationPermission.serviceDisabled;

    var perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied) {
      perm = await Geolocator.requestPermission();
    }
    return _mapPermission(perm);
  }

  static Future<GpsReading> getCurrentLocation() async {
    final status = await requestPermission();
    _throwIfNotGranted(status);

    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 20),
        ),
      );
      return GpsReading.fromPosition(position);
    } on TimeoutException {
      throw const LocationFailure(
        'Location request timed out. Ensure location access is enabled and try again.',
      );
    } catch (error) {
      throw LocationFailure(
        'Could not obtain current location: ${_friendlyError(error)}',
      );
    }
  }

  static Future<Stream<GpsReading>> getLocationStream() async {
    final status = await requestPermission();
    _throwIfNotGranted(status);

    final settings = const LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 5,
    );

    return Geolocator.getPositionStream(locationSettings: settings).map(
      GpsReading.fromPosition,
    );
  }

  static Future<UserModel> saveUserLocation({
    double? latitude,
    double? longitude,
    double? accuracy,
    bool? sharingActive,
  }) async {
    final activeToken = AuthService.token;
    if (activeToken == null || activeToken.isEmpty) {
      throw const ApiException('Please log in again.');
    }
    final body = <String, dynamic>{
      'latitude': ?latitude,
      'longitude': ?longitude,
      'accuracy': ?accuracy,
      'sharingActive': ?sharingActive,
    };
    final response = await ApiService.put(
      '/auth/location',
      token: activeToken,
      body: body,
    );
    final data = response['data'] as Map<String, dynamic>;
    final user = UserModel.fromJson(data['user'] as Map<String, dynamic>);
    AuthService.currentUser = user;
    return user;
  }

  static double distanceKm(
    double startLat,
    double startLng,
    double endLat,
    double endLng,
  ) {
    final meters = Geolocator.distanceBetween(startLat, startLng, endLat, endLng);
    return meters / 1000.0;
  }

  static Future<bool> openAppSettings() async {
    if (kIsWeb) return false;
    return Geolocator.openAppSettings();
  }

  static Future<bool> openLocationSettings() async {
    if (kIsWeb) return false;
    return Geolocator.openLocationSettings();
  }

  static FarmLocationPermission _mapPermission(LocationPermission perm) {
    switch (perm) {
      case LocationPermission.always:
      case LocationPermission.whileInUse:
        return FarmLocationPermission.granted;
      case LocationPermission.deniedForever:
        return FarmLocationPermission.deniedForever;
      case LocationPermission.denied:
      case LocationPermission.unableToDetermine:
        return FarmLocationPermission.denied;
    }
  }

  static void _throwIfNotGranted(FarmLocationPermission status) {
    switch (status) {
      case FarmLocationPermission.granted:
        return;
      case FarmLocationPermission.serviceDisabled:
        throw const LocationFailure(
          'Location services are turned off. Enable GPS / device location and retry.',
          permissionState: FarmLocationPermission.serviceDisabled,
        );
      case FarmLocationPermission.deniedForever:
        throw const LocationFailure(
          'Location permission is permanently denied. Allow location access in your browser site settings or app settings.',
          permissionState: FarmLocationPermission.deniedForever,
        );
      case FarmLocationPermission.denied:
        throw const LocationFailure(
          'Location permission was denied. Please grant permission to fetch your coordinates.',
          permissionState: FarmLocationPermission.denied,
        );
    }
  }

  static String _friendlyError(Object error) {
    final msg = error.toString();
    if (msg.contains('PositionUpdateException') || msg.contains('denied')) {
      return 'Permission denied or location unavailable in browser settings.';
    }
    return msg;
  }
}
