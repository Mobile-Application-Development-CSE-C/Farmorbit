import '../models/booking_model.dart';
import 'api_service.dart';
import 'auth_service.dart';

class BookingService {
  static Future<List<BookingModel>> getMine() async {
    final activeToken = AuthService.token;
    if (activeToken == null || activeToken.isEmpty) {
      throw const ApiException('Please log in again.');
    }
    final response = await ApiService.get('/bookings/my', token: activeToken);
    final data = response['data'] as Map<String, dynamic>;
    return (data['bookings'] as List)
        .map((item) => BookingModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  static Future<BookingModel> create({
    required String machineryId,
    required DateTime startDate,
    required DateTime endDate,
    bool operatorRequested = false,
    bool transportRequested = false,
    String notes = '',
    double? destinationLatitude,
    double? destinationLongitude,
  }) async {
    final activeToken = AuthService.token;
    if (activeToken == null || activeToken.isEmpty) {
      throw const ApiException('Please log in again.');
    }
    final response = await ApiService.post(
      '/bookings',
      token: activeToken,
      body: {
        'machineryId': machineryId,
        'startDate': startDate.toIso8601String(),
        'endDate': endDate.toIso8601String(),
        'operatorRequested': operatorRequested,
        'transportRequested': transportRequested,
        'notes': notes,
        if (destinationLatitude != null && destinationLongitude != null) ...{
          'destinationLatitude': destinationLatitude,
          'destinationLongitude': destinationLongitude,
        },
      },
    );
    final data = response['data'] as Map<String, dynamic>;
    return BookingModel.fromJson(data['booking'] as Map<String, dynamic>);
  }

  static Future<BookingModel> updateStatus(
    String id,
    String status, {
    String? conditionStatus,
    String? returnNotes,
  }) async {
    final activeToken = AuthService.token;
    if (activeToken == null || activeToken.isEmpty) {
      throw const ApiException('Please log in again.');
    }
    final response = await ApiService.patch(
      '/bookings/$id/status',
      token: activeToken,
      body: {
        'status': status,
        'conditionStatus': ?conditionStatus,
        'returnNotes': ?returnNotes,
      },
    );
    final data = response['data'] as Map<String, dynamic>;
    return BookingModel.fromJson(data['booking'] as Map<String, dynamic>);
  }
}
