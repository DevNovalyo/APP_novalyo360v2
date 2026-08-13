import 'dart:convert';
import 'package:flutter/material.dart';
import 'api_service.dart';
import 'storage_service.dart';

class AuthService extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  final StorageService _storageService = StorageService();

  bool _isAuthenticated = false;
  bool _isLoading;
  String? _errorMessage;

  AuthService({bool isLoading = true}) : _isLoading = isLoading;

  bool get isAuthenticated => _isAuthenticated;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> checkAuth() async {
    try {
      final token = await _storageService.getAccessToken();
      _isAuthenticated = token != null;
    } catch (e) {
      _errorMessage = 'Error checking auth: $e';
      _isAuthenticated = false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.post('/api/login', {
        'email': email,
        'password': password,
      });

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
          _isAuthenticated = true;
          _isLoading = false;
          notifyListeners();
          return true;
        }
      } else {
        final data = jsonDecode(response.body);
        _errorMessage = data['message'] ?? 'Login failed with status ${response.statusCode}';
      }
    } catch (e) {
      _errorMessage = 'An error occurred: $e';
    }

    _isAuthenticated = false;
    _isLoading = false;
    notifyListeners();
    return false;
  }

  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();

    await _storageService.clearAuth();
    _isAuthenticated = false;
    
    _isLoading = false;
    notifyListeners();
  }
}
