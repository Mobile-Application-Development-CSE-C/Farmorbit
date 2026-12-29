import 'dart:convert';
import 'dart:math' as math;

import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

import '../models/tracking_model.dart';

class RoutingService {
  static const String _osrmBase = 'https://router.project-osrm.org/route/v1/driving';

  /// Pure Dart Haversine formula (straight-line distance in km).
  /// Never confuse this with actual driving road distance.
  static double haversineKm(LatLng from, LatLng to) {
    const earthRadiusKm = 6371.0;
    final dLat = _toRad(to.latitude - from.latitude);
    final dLng = _toRad(to.longitude - from.longitude);
    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_toRad(from.latitude)) *
            math.cos(_toRad(to.latitude)) *
            math.sin(dLng / 2) *
            math.sin(dLng / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return earthRadiusKm * c;
  }

  static double _toRad(double deg) => deg * math.pi / 180.0;

  /// Fetches actual driving road distance, ETA, and GeoJSON polyline from OSRM.
  /// Returns an error message when routing fails; never fabricates distance or ETA.
  static Future<RouteResult> getDrivingRoute(LatLng origin, LatLng destination) async {
    final coordsPath =
        '${origin.longitude.toStringAsFixed(6)},${origin.latitude.toStringAsFixed(6)};'
        '${destination.longitude.toStringAsFixed(6)},${destination.latitude.toStringAsFixed(6)}';
    final uri = Uri.parse('$_osrmBase/$coordsPath?overview=full&geometries=geojson');

    try {
      final response = await http.get(uri).timeout(const Duration(seconds: 12));
      if (response.statusCode != 200) {
        return const RouteResult(
          errorMessage: 'Road routing service unavailable right now. Straight-line distance shown.',
        );
      }
      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic> || decoded['code'] != 'Ok') {
        return const RouteResult(
          errorMessage: 'No driving route found between these coordinates.',
        );
      }
      final routes = decoded['routes'];
      if (routes is! List || routes.isEmpty) {
        return const RouteResult(
          errorMessage: 'No driving route returned by OSRM.',
        );
      }
      final first = routes.first as Map<String, dynamic>;
      final distMeters = (first['distance'] as num?)?.toDouble();
      final durSeconds = (first['duration'] as num?)?.toDouble();
      if (distMeters == null || durSeconds == null) {
        return const RouteResult(
          errorMessage: 'Incomplete route data received from OSRM.',
        );
      }

      final geometry = first['geometry'] as Map<String, dynamic>?;
      final coordsList = geometry?['coordinates'] as List? ?? const [];
      final points = <LatLng>[];
      for (final raw in coordsList) {
        if (raw is List && raw.length >= 2) {
          final lon = (raw[0] as num?)?.toDouble();
          final lat = (raw[1] as num?)?.toDouble();
          if (lat != null && lon != null && lat.isFinite && lon.isFinite) {
            points.add(LatLng(lat, lon));
          }
        }
      }

      return RouteResult(
        distanceKm: distMeters / 1000.0,
        durationMinutes: durSeconds / 60.0,
        polyline: points,
      );
    } catch (_) {
      return const RouteResult(
        errorMessage: 'Could not reach OSRM routing service (offline or timeout).',
      );
    }
  }

  static String externalOsmDirectionsUrl(LatLng from, LatLng to) {
    return 'https://www.openstreetmap.org/directions?engine=fossgis_osrm_car&route='
        '${from.latitude.toStringAsFixed(6)}%2C${from.longitude.toStringAsFixed(6)}%3B'
        '${to.latitude.toStringAsFixed(6)}%2C${to.longitude.toStringAsFixed(6)}';
  }
}
