import 'dart:convert';
import 'package:flutter/material.dart';
import 'api_service.dart';
import '../models/dashboard_stats.dart';

class DashboardService extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  DashboardStats? _stats;
  bool _isLoading = false;
  String? _errorMessage;

  DashboardStats? get stats => _stats;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchStats() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.get('/api/client/dashboard');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        _stats = DashboardStats.fromJson(data);
      } else {
        _errorMessage = 'Failed to load dashboard stats: ${response.statusCode}';
      }
    } catch (e) {
      _errorMessage = 'Error fetching dashboard stats: $e';
    }

    _isLoading = false;
    notifyListeners();
  }
}
