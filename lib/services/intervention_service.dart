import 'dart:convert';
import 'package:flutter/material.dart';
import 'api_service.dart';
import '../models/intervention.dart';

class InterventionService extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<Intervention> _interventions = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Intervention> get interventions => _interventions;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchInterventions() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.get('/api/client/interventions');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final paginated = PaginatedInterventions.fromJson(data);
        _interventions = paginated.data;
      } else {
        _errorMessage = 'Failed to load interventions: ${response.statusCode}';
      }
    } catch (e) {
      _errorMessage = 'Error fetching interventions: $e';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<Intervention?> fetchInterventionDetail(int id) async {
    try {
      final response = await _apiService.get('/api/client/interventions/$id');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return Intervention.fromJson(data);
      }
    } catch (e) {
      // Log error
    }
    return null;
  }
}
