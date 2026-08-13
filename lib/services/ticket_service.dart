import 'dart:convert';
import 'package:flutter/material.dart';
import 'api_service.dart';
import '../models/ticket.dart';

class TicketService extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<Ticket> _tickets = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Ticket> get tickets => _tickets;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchTickets() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.get('/api/client/tickets');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List<dynamic> ticketList = data['data'] ?? [];
        _tickets = ticketList.map((json) => Ticket.fromJson(json)).toList();
      } else {
        _errorMessage = 'Failed to load tickets: ${response.statusCode}';
      }
    } catch (e) {
      _errorMessage = 'Error fetching tickets: $e';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<Ticket?> fetchTicketDetail(int id) async {
    try {
      final response = await _apiService.get('/api/client/tickets/$id');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final ticketData = data['data'] is Map<String, dynamic> ? data['data'] : data;
        return Ticket.fromJson(ticketData);
      }
    } catch (e) {
      // Log error
    }
    return null;
  }

  Future<bool> createTicket(Map<String, dynamic> ticketData) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.post('/api/client/tickets', ticketData);

      if (response.statusCode == 201 || response.statusCode == 200) {
        await fetchTickets(); // Refresh list
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = 'Failed to create ticket: ${response.statusCode}';
      }
    } catch (e) {
      _errorMessage = 'Error creating ticket: $e';
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  Future<bool> addMessage(int ticketId, String subject, String message) async {
    try {
      final response = await _apiService.post(
        '/api/client/tickets/$ticketId/messages',
        {
          'subject': subject,
          'message': message,
        },
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        return true;
      }
    } catch (e) {
      // Log error
    }
    return false;
  }
}
