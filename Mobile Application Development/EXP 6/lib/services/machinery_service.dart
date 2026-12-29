import '../models/machinery_model.dart';
import 'api_service.dart';
import 'auth_service.dart';

class MachineryService {
  static Future<List<MachineryModel>> getAvailable({
    String? category,
    String? search,
  }) async {
    final response = await ApiService.get('/machinery', query: {
      if (category != null && category.isNotEmpty && category != 'All')
        'category': category,
      if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
    });
    final data = response['data'] as Map<String, dynamic>;
    return (data['machinery'] as List)
        .map((item) => MachineryModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  static Future<List<MachineryModel>> getNearby({
    double? lat,
    double? lng,
    double? maxKm,
    String? category,
  }) async {
    final query = <String, String>{
      if (lat != null && lng != null) ...{
        'lat': lat.toString(),
        'lng': lng.toString(),
      },
      if (maxKm != null) 'maxKm': maxKm.toString(),
      if (category != null && category.isNotEmpty && category != 'All')
        'category': category,
    };
    final response = await ApiService.get('/machinery/nearby', query: query);
    final data = response['data'] as Map<String, dynamic>;
    return (data['machinery'] as List)
        .map((item) => MachineryModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  static Future<MachineryModel> updateLocation(
    String id, {
    required double latitude,
    required double longitude,
    double? accuracy,
  }) async {
    final activeToken = AuthService.token;
    if (activeToken == null || activeToken.isEmpty) {
      throw const ApiException('Please log in again.');
    }
    final response = await ApiService.put(
      '/machinery/$id/location',
      token: activeToken,
      body: {
        'latitude': latitude,
        'longitude': longitude,
        'accuracy': accuracy,
      },
    );
    final data = response['data'] as Map<String, dynamic>;
    return MachineryModel.fromJson(data['machinery'] as Map<String, dynamic>);
  }

  static Future<MachineryModel> getById(String id) async {
    final response = await ApiService.get('/machinery/$id');
    final data = response['data'] as Map<String, dynamic>;
    return MachineryModel.fromJson(data['machinery'] as Map<String, dynamic>);
  }

  static Future<List<MachineryModel>> getMine() async {
    final activeToken = AuthService.token;
    if (activeToken == null || activeToken.isEmpty) {
      throw const ApiException('Please log in again.');
    }
    final response = await ApiService.get(
      '/machinery/my',
      token: activeToken,
    );
    final data = response['data'] as Map<String, dynamic>;
    return (data['machinery'] as List)
        .map((item) => MachineryModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  static Future<MachineryModel> create({
    required String name,
    required String category,
    required String description,
    required double pricePerDay,
    required String location,
    bool availability = true,
  }) async {
    final activeToken = AuthService.token;
    if (activeToken == null || activeToken.isEmpty) {
      throw const ApiException('Please log in again.');
    }
    final response = await ApiService.post(
      '/machinery',
      token: activeToken,
      body: {
        'name': name,
        'category': category,
        'description': description,
        'pricePerDay': pricePerDay,
        'location': location,
        'availability': availability,
      },
    );
    final data = response['data'] as Map<String, dynamic>;
    return MachineryModel.fromJson(data['machinery'] as Map<String, dynamic>);
  }

  static Future<MachineryModel> update(
    String id, {
    String? name,
    String? category,
    String? description,
    double? pricePerDay,
    String? location,
    bool? availability,
    String? maintenanceStatus,
    String? serviceNotes,
  }) async {
    final activeToken = AuthService.token;
    if (activeToken == null || activeToken.isEmpty) {
      throw const ApiException('Please log in again.');
    }
    final body = <String, dynamic>{
      'name': ?name,
      'category': ?category,
      'description': ?description,
      'pricePerDay': ?pricePerDay,
      'location': ?location,
      'availability': ?availability,
      'maintenanceStatus': ?maintenanceStatus,
      'serviceNotes': ?serviceNotes,
    };
    final response = await ApiService.put(
      '/machinery/$id',
      token: activeToken,
      body: body,
    );
    final data = response['data'] as Map<String, dynamic>;
    return MachineryModel.fromJson(data['machinery'] as Map<String, dynamic>);
  }

  static Future<void> delete(String id) async {
    final activeToken = AuthService.token;
    if (activeToken == null || activeToken.isEmpty) {
      throw const ApiException('Please log in again.');
    }
    await ApiService.delete('/machinery/$id', token: activeToken);
  }
}
