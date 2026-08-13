import 'dart:convert';
import 'package:flutter/material.dart';
import 'api_service.dart';
import '../models/lookup.dart';

class LookupService extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  LookupsData? _lookups;
  bool _isLoading = false;

  LookupsData? get lookups => _lookups;
  bool get isLoading => _isLoading;

  Future<void> fetchLookups() async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _apiService.get('/api/client/lookups');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        _lookups = LookupsData.fromJson(data);
      }
    } catch (e) {
      // Log error
    }

    _isLoading = false;
    notifyListeners();
  }
}
