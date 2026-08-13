import 'dart:convert';
import 'package:flutter/material.dart';
import 'api_service.dart';
import '../models/document.dart';

class DocumentService extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<ClientDocument> _documents = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<ClientDocument> get documents => _documents;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchDocuments() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.get('/api/client/documents');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List<dynamic> list = data['data'] ?? [];
        _documents = list.map((json) => ClientDocument.fromJson(json)).toList();
      } else {
        _errorMessage = 'Failed to load documents: ${response.statusCode}';
      }
    } catch (e) {
      _errorMessage = 'Error fetching documents: $e';
    }

    _isLoading = false;
    notifyListeners();
  }
}
