import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logger/logger.dart';
import 'dart:convert';
import '../config/app_config.dart';

final _log = Logger();

/// Exception thrown when authentication fails (401 or token refresh fails)
class AuthException implements Exception {
  final String message;
  final int? statusCode;

  AuthException(this.message, {this.statusCode});

  @override
  String toString() => 'AuthException: $message (status: $statusCode)';
}

/// HTTP API client with JWT authentication
class ApiClient {
  final http.Client _httpClient;
  final FlutterSecureStorage _secureStorage;
  static const String _tokenKey = 'auth_token';
  bool _isRefreshing = false;

  ApiClient({
    http.Client? httpClient,
    FlutterSecureStorage? secureStorage,
  })  : _httpClient = httpClient ?? http.Client(),
        _secureStorage = secureStorage ?? const FlutterSecureStorage();

  /// GET request with auth header, with lazy 401 refresh
  Future<http.Response> get(String path) async {
    final response = await _getWithRefresh(path, () async {
      final headers = await _getHeaders();
      final url = Uri.parse('${AppConfig.getApiBaseUrl()}$path');
      return _httpClient.get(url, headers: headers);
    });
    return response;
  }

  /// POST request with auth header and JSON body, with lazy 401 refresh
  Future<http.Response> post(String path, {required Map<String, dynamic> body}) async {
    final response = await _getWithRefresh(path, () async {
      final headers = await _getHeaders();
      final url = Uri.parse('${AppConfig.getApiBaseUrl()}$path');
      return _httpClient.post(
        url,
        headers: headers,
        body: jsonEncode(body),
      );
    });
    return response;
  }

  /// PUT request with auth header and JSON body, with lazy 401 refresh
  Future<http.Response> put(String path, {required Map<String, dynamic> body}) async {
    final response = await _getWithRefresh(path, () async {
      final headers = await _getHeaders();
      final url = Uri.parse('${AppConfig.getApiBaseUrl()}$path');
      return _httpClient.put(
        url,
        headers: headers,
        body: jsonEncode(body),
      );
    });
    return response;
  }

  /// DELETE request with auth header, with lazy 401 refresh
  Future<http.Response> delete(String path) async {
    final response = await _getWithRefresh(path, () async {
      final headers = await _getHeaders();
      final url = Uri.parse('${AppConfig.getApiBaseUrl()}$path');
      return _httpClient.delete(url, headers: headers);
    });
    return response;
  }

  /// Execute HTTP request with automatic retry on 401 after token refresh
  Future<http.Response> _getWithRefresh(
    String path,
    Future<http.Response> Function() requestFn,
  ) async {
    var response = await requestFn();

    // If unauthorized, try to refresh token and retry once
    if (response.statusCode == 401) {
      _log.i('[ApiClient] Received 401, attempting token refresh');
      
      // Prevent multiple simultaneous refresh attempts
      if (_isRefreshing) {
        _log.w('[ApiClient] Already refreshing token, throwing AuthException');
        throw AuthException('Token refresh already in progress', statusCode: 401);
      }

      _isRefreshing = true;
      try {
        await _refreshTokenDirectly();
        _log.i('[ApiClient] Token refreshed, retrying request');
        response = await requestFn();
      } catch (e) {
        _log.e('[ApiClient] Token refresh failed: $e');
        await clearToken();
        throw AuthException('Token refresh failed', statusCode: 401);
      } finally {
        _isRefreshing = false;
      }
    }

    // If still 401 after retry, clear token and throw
    if (response.statusCode == 401) {
      _log.w('[ApiClient] Still 401 after refresh, clearing token');
      await clearToken();
      throw AuthException('Unauthorized: invalid or expired token', statusCode: 401);
    }

    return response;
  }

  /// Refresh JWT token directly via /api/v1/auth/refresh endpoint
  /// This is called internally by lazy refresh; AuthService should not call this directly
  Future<void> _refreshTokenDirectly() async {
    try {
      final headers = await _getHeaders();
      final url = Uri.parse('${AppConfig.getApiBaseUrl()}/api/v1/auth/refresh');
      final response = await _httpClient.post(url, headers: headers);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final newToken = data['token'] as String?;
        
        if (newToken != null) {
          await setToken(newToken);
          _log.i('[ApiClient] Token refreshed successfully');
          return;
        }
      }

      throw Exception('Refresh failed with status ${response.statusCode}');
    } catch (e) {
      _log.e('[ApiClient] Direct refresh failed: $e');
      rethrow;
    }
  }

  /// Store JWT token in secure storage
  Future<void> setToken(String token) async {
    await _secureStorage.write(key: _tokenKey, value: token);
  }

  /// Retrieve JWT token from secure storage
  Future<String?> getToken() async {
    return _secureStorage.read(key: _tokenKey);
  }

  /// Clear stored JWT token
  Future<void> clearToken() async {
    await _secureStorage.delete(key: _tokenKey);
  }

  /// Build headers with authorization if token exists
  Future<Map<String, String>> _getHeaders() async {
    final token = await getToken();
    final headers = {
      'Content-Type': 'application/json',
    };
    if (token != null) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }
}

final apiClientProvider = Provider<ApiClient>((ref) => ApiClient());
