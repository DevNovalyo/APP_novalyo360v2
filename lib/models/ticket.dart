class Ticket {
  final int id;
  final String subject;
  final String description;
  final String clientName;
  final String statusName;
  final String statusColor;
  final String createdAt;
  final List<TicketMessage> messages;
  final List<StateChange> stateChanges;
  final String? translatedType;
  final String? translatedCriticityClient;
  final String? clientAddress;
  final String? internalNotes;

  Ticket({
    required this.id,
    required this.subject,
    required this.description,
    required this.clientName,
    required this.statusName,
    required this.statusColor,
    required this.createdAt,
    this.messages = const [],
    this.stateChanges = const [],
    this.translatedType,
    this.translatedCriticityClient,
    this.clientAddress,
    this.internalNotes,
  });

  factory Ticket.fromJson(Map<String, dynamic> json) {
    var messagesList = json['messages'] as List? ?? [];
    var stateChangesList = (json['state_logs'] ?? json['state_changes']) as List? ?? [];

    return Ticket(
      id: _toInt(json['id']),
      subject: json['subject']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      clientName: json['client_name']?.toString() ?? '',
      statusName: json['status_name']?.toString() ?? '',
      statusColor: json['status_color']?.toString() ?? '#000000',
      createdAt: json['created_at']?.toString() ?? '',
      messages: messagesList
          .whereType<Map<String, dynamic>>()
          .map((m) => TicketMessage.fromJson(m))
          .toList(),
      stateChanges: stateChangesList
          .whereType<Map<String, dynamic>>()
          .map((s) => StateChange.fromJson(s))
          .toList(),
      translatedType: json['translated_type']?.toString(),
      translatedCriticityClient: json['translated_criticity_client']?.toString(),
      clientAddress: json['client'] is Map<String, dynamic> ? json['client']['full_address']?.toString() : null,
      internalNotes: json['internal_notes']?.toString(),
    );
  }

  static int _toInt(dynamic value) {
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }
}

class TicketMessage {
  final int id;
  final String? subject;
  final String message;
  final bool isFromClient;
  final String createdAt;

  TicketMessage({
    required this.id,
    this.subject,
    required this.message,
    required this.isFromClient,
    required this.createdAt,
  });

  factory TicketMessage.fromJson(Map<String, dynamic> json) {
    return TicketMessage(
      id: Ticket._toInt(json['id']),
      subject: json['subject']?.toString(),
      message: json['message']?.toString() ?? '',
      isFromClient: _toBool(json['is_from_client']),
      createdAt: json['created_at']?.toString() ?? '',
    );
  }

  static bool _toBool(dynamic value) {
    if (value is bool) return value;
    if (value is int) return value == 1;
    if (value is String) return value.toLowerCase() == 'true' || value == '1';
    return false;
  }
}

class StateChange {
  final int id;
  final String stateName;
  final String createdAt;
  final String? note;

  StateChange({
    required this.id,
    required this.stateName,
    required this.createdAt,
    this.note,
  });

  factory StateChange.fromJson(Map<String, dynamic> json) {
    return StateChange(
      id: Ticket._toInt(json['id']),
      stateName: (json['status_name'] ?? json['state_name'])?.toString() ?? '',
      createdAt: json['created_at']?.toString() ?? '',
      note: json['note']?.toString(),
    );
  }
}
