import 'dart:convert';
import 'package:flutter/material.dart';
import 'api_service.dart';
import '../models/vp_visit.dart';

class VpVisitService extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<VpVisit> _visits = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<VpVisit> get visits => _visits;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchVpVisits() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.get('/api/client/vp-visits');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final paginated = PaginatedVpVisits.fromJson(data);
        _visits = paginated.data;
      } else {
        _errorMessage = 'Failed to load VP visits: \${response.statusCode}';
      }
    } catch (e) {
      _errorMessage = 'Error fetching VP visits: $e';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<VpVisit?> fetchVpVisitDetail(int id) async {
    try {
      final response = await _apiService.get('/api/client/vp-visits/$id');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final visitData = data is Map && data.containsKey('data')
            ? data['data']
            : data;
        return VpVisit.fromJson(visitData);
      }
    } catch (e) {
      // Log error
    }
    return null;
  }
}
