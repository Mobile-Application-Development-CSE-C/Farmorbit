import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

class ApiService {
  static const _configuredUrl = String.fromEnvironment('API_BASE_URL');

  static String get baseUrl {
    if (_configuredUrl.isNotEmpty) return _configuredUrl;
    return kIsWeb ? 'http://localhost:5001/api' : 'http://10.0.2.2:5001/api';
  }

  static Future<Map<String, dynamic>> get(
    String path, {
    String? token,
    Map<String, String>? query,
  }) async {
    final uri = Uri.parse('$baseUrl$path').replace(
      queryParameters: query == null || query.isEmpty ? null : query,
    );
    return _send(() => http.get(uri, headers: _headers(token)));
  }

  static Future<Map<String, dynamic>> post(
    String path, {
    Map<String, dynamic>? body,
    String? token,
  }) async {
    final uri = Uri.parse('$baseUrl$path');
    return _send(
      () => http.post(uri, headers: _headers(token), body: jsonEncode(body ?? {})),
    );
  }

  static Future<Map<String, dynamic>> put(
    String path, {
    required Map<String, dynamic> body,
    required String token,
  }) async {
    final uri = Uri.parse('$baseUrl$path');
    return _send(
      () => http.put(uri, headers: _headers(token), body: jsonEncode(body)),
    );
  }

  static Future<Map<String, dynamic>> patch(
    String path, {
    required Map<String, dynamic> body,
    required String token,
  }) async {
    final uri = Uri.parse('$baseUrl$path');
    return _send(
      () => http.patch(uri, headers: _headers(token), body: jsonEncode(body)),
    );
  }

  static Future<Map<String, dynamic>> delete(
    String path, {
    required String token,
  }) async {
    final uri = Uri.parse('$baseUrl$path');
    return _send(() => http.delete(uri, headers: _headers(token)));
  }

  static Map<String, String> _headers(String? token) => {
        'Content-Type': 'application/json',
        if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
      };

  static Future<Map<String, dynamic>> _send(
      Future<http.Response> Function() request) async {
    try {
      final response = await request().timeout(const Duration(seconds: 20));
      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw const ApiException('The server returned an invalid response.');
      }
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw ApiException(
          (decoded['message'] ?? 'Request failed.').toString(),
          statusCode: response.statusCode,
        );
      }
      return decoded;
    } on ApiException {
      rethrow;
    } on FormatException {
      throw const ApiException('The server returned invalid JSON.');
    } on Exception catch (error) {
      throw ApiException(
        error.toString().contains('TimeoutException')
            ? 'The request timed out. Check the backend connection.'
            : 'Could not reach the backend. Check the API URL and network connection.',
      );
    }
  }
}
