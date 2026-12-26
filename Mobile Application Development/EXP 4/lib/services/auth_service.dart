import 'package:shared_preferences/shared_preferences.dart';

import '../models/user_model.dart';
import 'api_service.dart';

class AuthService {
  static const _tokenKey = 'farmorbit_jwt_token';

  static String? token;
  static UserModel? currentUser;

  static Future<UserModel> register({
    required String fullName,
    required String email,
    required String password,
    required String role,
    String phoneNumber = '',
    String location = '',
  }) async {
    final response = await ApiService.post('/auth/register', body: {
      'fullName': fullName,
      'email': email,
      'password': password,
      'role': role,
      'phoneNumber': phoneNumber,
      'location': location,
    });
    final data = response['data'] as Map<String, dynamic>;
    return UserModel.fromJson(data['user'] as Map<String, dynamic>);
  }

  static Future<UserModel> login({
    required String email,
    required String password,
    required String expectedRole,
    bool rememberMe = false,
  }) async {
    final response = await ApiService.post('/auth/login', body: {
      'email': email,
      'password': password,
    });
    final data = response['data'] as Map<String, dynamic>;
    final user = UserModel.fromJson(data['user'] as Map<String, dynamic>);
    if (user.role != expectedRole) {
      throw const ApiException(
        'Choose the account type registered with this email.',
      );
    }
    token = data['token'].toString();
    currentUser = user;

    try {
      final prefs = await SharedPreferences.getInstance();
      if (rememberMe) {
        await prefs.setString(_tokenKey, token!);
      } else {
        await prefs.remove(_tokenKey);
      }
    } catch (_) {
      // Non-fatal in environments where local storage is unavailable (e.g., widget tests).
    }
    return user;
  }

  static Future<UserModel?> restoreSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedToken = prefs.getString(_tokenKey);
      if (savedToken == null || savedToken.isEmpty) return null;

      token = savedToken;
      final response = await ApiService.get('/auth/me', token: savedToken);
      final data = response['data'] as Map<String, dynamic>;
      final user = UserModel.fromJson(data['user'] as Map<String, dynamic>);
      currentUser = user;
      return user;
    } on ApiException catch (error) {
      if (error.statusCode == 401 || error.statusCode == 404) {
        await logout();
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  static Future<UserModel> refreshProfile() async {
    final activeToken = token;
    if (activeToken == null || activeToken.isEmpty) {
      throw const ApiException('Please log in again.');
    }
    final response = await ApiService.get('/auth/me', token: activeToken);
    final data = response['data'] as Map<String, dynamic>;
    final user = UserModel.fromJson(data['user'] as Map<String, dynamic>);
    currentUser = user;
    return user;
  }

  static Future<UserModel> updateProfile({
    required String fullName,
    String phoneNumber = '',
    String location = '',
  }) async {
    final activeToken = token;
    if (activeToken == null || activeToken.isEmpty) {
      throw const ApiException('Please log in again.');
    }
    final response = await ApiService.put(
      '/auth/profile',
      token: activeToken,
      body: {
        'fullName': fullName,
        'phoneNumber': phoneNumber,
        'location': location,
      },
    );
    final data = response['data'] as Map<String, dynamic>;
    final user = UserModel.fromJson(data['user'] as Map<String, dynamic>);
    currentUser = user;
    return user;
  }

  static Future<void> logout() async {
    token = null;
    currentUser = null;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_tokenKey);
    } catch (_) {
      // Ignore storage errors on logout.
    }
  }
}
