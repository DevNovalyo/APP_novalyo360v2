import 'dart:convert';
import 'package:http/http.dart' as http;
import 'storage_service.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  final String baseUrl = 'https://360.novalyo.fr';
  final StorageService _storageService = StorageService();
  String? _tenantDomain;

  void setTenantDomain(String? domain) {
    _tenantDomain = domain;
  }

  Map<String, String> _getHeaders(String? token) {
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (token != null) {
      headers['Authorization'] = 'Bearer $token';
    }
    if (_tenantDomain != null) {
      headers['X-Tenant-Domain'] = _tenantDomain!;
    }
    return headers;
  }

  Future<http.Response> get(String path) async {
    return _authenticatedRequest(() async {
      final token = await _storageService.getAccessToken();
      final url = Uri.parse('$baseUrl$path');
      return http.get(url, headers: _getHeaders(token));
    });
  }

  Future<http.Response> post(String path, Map<String, dynamic>? body) async {
    return _authenticatedRequest(() async {
      final token = await _storageService.getAccessToken();
      final url = Uri.parse('$baseUrl$path');
      return http.post(
        url,
        headers: _getHeaders(token),
        body: body != null ? jsonEncode(body) : null,
      );
    });
  }

  Future<http.Response> put(String path, Map<String, dynamic>? body) async {
    return _authenticatedRequest(() async {
      final token = await _storageService.getAccessToken();
      final url = Uri.parse('$baseUrl$path');
      return http.put(
        url,
        headers: _getHeaders(token),
        body: body != null ? jsonEncode(body) : null,
      );
    });
  }

  Future<http.Response> delete(String path) async {
    return _authenticatedRequest(() async {
      final token = await _storageService.getAccessToken();
      final url = Uri.parse('$baseUrl$path');
      return http.delete(url, headers: _getHeaders(token));
    });
  }

  Future<http.Response> _authenticatedRequest(Future<http.Response> Function() requestFn) async {
    var response = await requestFn();

    if (response.statusCode == 401) {
      // Attempt token refresh
      final refreshed = await _refreshToken();
      if (refreshed) {
        // Retry the request
        response = await requestFn();
      }
    }

    return response;
  }

  Future<bool> _refreshToken() async {
    final refreshToken = await _storageService.getRefreshToken();
    if (refreshToken == null) return false;

    try {
      final url = Uri.parse('$baseUrl/api/refresh');
      final response = await http.post(
        url,
        headers: _getHeaders(null),
        body: jsonEncode({'refresh_token': refreshToken}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['access_token'] != null && data['refresh_token'] != null) {
          await _storageService.saveTokens(
            accessToken: data['access_token'],
            refreshToken: data['refresh_token'],
          );
          if (data['locale'] != null) {
            await _storageService.saveLocale(data['locale']);
          }
          return true;
        }
      }
    } catch (e) {
      // Log error or handle gracefully
    }

    // If refresh fails, clear auth tokens
    await _storageService.clearAuth();
    return false;
  }
}
