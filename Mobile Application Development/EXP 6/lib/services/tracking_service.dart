import '../models/tracking_model.dart';
import 'api_service.dart';
import 'auth_service.dart';

class TrackingService {
  static String _requireToken() {
    final activeToken = AuthService.token;
    if (activeToken == null || activeToken.isEmpty) {
      throw const ApiException('Please log in again.');
    }
    return activeToken;
  }

  static Future<DeliveryTrackingModel> getTracking(String bookingId) async {
    final response = await ApiService.get(
      '/tracking/$bookingId',
      token: _requireToken(),
    );
    final data = response['data'] as Map<String, dynamic>;
    return DeliveryTrackingModel.fromJson(
      data['tracking'] as Map<String, dynamic>,
    );
  }

  static Future<DeliveryTrackingModel> setDestination(
    String bookingId, {
    required double latitude,
    required double longitude,
  }) async {
    final response = await ApiService.put(
      '/tracking/$bookingId/destination',
      token: _requireToken(),
      body: {
        'latitude': latitude,
        'longitude': longitude,
      },
    );
    final data = response['data'] as Map<String, dynamic>;
    return DeliveryTrackingModel.fromJson(
      data['tracking'] as Map<String, dynamic>,
    );
  }

  static Future<DeliveryTrackingModel> updateStatus(
    String bookingId,
    String status, {
    String note = '',
  }) async {
    final response = await ApiService.patch(
      '/tracking/$bookingId/status',
      token: _requireToken(),
      body: {
        'status': status,
        'note': note,
      },
    );
    final data = response['data'] as Map<String, dynamic>;
    return DeliveryTrackingModel.fromJson(
      data['tracking'] as Map<String, dynamic>,
    );
  }

  static Future<DeliveryTrackingModel> publishLocation(
    String bookingId, {
    double? latitude,
    double? longitude,
    double? accuracy,
    bool sharingActive = true,
  }) async {
    final response = await ApiService.post(
      '/tracking/$bookingId/location',
      token: _requireToken(),
      body: {
        'latitude': ?latitude,
        'longitude': ?longitude,
        'accuracy': ?accuracy,
        'sharingActive': sharingActive,
      },
    );
    final data = response['data'] as Map<String, dynamic>;
    return DeliveryTrackingModel.fromJson(
      data['tracking'] as Map<String, dynamic>,
    );
  }
}
