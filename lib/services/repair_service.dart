import 'dart:convert';
import 'package:flutter/material.dart';
import 'api_service.dart';
import '../models/repair.dart';

class RepairService extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<Repair> _repairs = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Repair> get repairs => _repairs;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchRepairs() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.get('/api/client/repairs');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List<dynamic> list = data['data'] ?? [];
        _repairs = list.map((json) => Repair.fromJson(json)).toList();
      } else {
        _errorMessage = 'Failed to load repairs: ${response.statusCode}';
      }
    } catch (e) {
      _errorMessage = 'Error fetching repairs: $e';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<Repair?> fetchRepairDetail(int id) async {
    try {
      final response = await _apiService.get('/api/client/repairs/$id');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return Repair.fromJson(data);
      }
    } catch (e) {
      // Log error
    }
    return null;
  }

  Future<bool> createRepair(Map<String, dynamic> repairData) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.post('/api/client/repairs', repairData);

      if (response.statusCode == 201 || response.statusCode == 200) {
        await fetchRepairs(); // Refresh list
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = 'Failed to create repair: ${response.statusCode}';
      }
    } catch (e) {
      _errorMessage = 'Error creating repair: $e';
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }
}
