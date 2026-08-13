import 'user.dart';

class InterventionStatus {
  final int id;
  final String name;
  final String? color;
  final String? description;
  final String? translatedName;

  InterventionStatus({
    required this.id,
    required this.name,
    this.color,
    this.description,
    this.translatedName,
  });

  factory InterventionStatus.fromJson(Map<String, dynamic> json) {
    return InterventionStatus(
      id: json['id'] ?? 0,
      name: json['name']?.toString() ?? '',
      color: json['color']?.toString(),
      description: json['description']?.toString(),
      translatedName: json['translated_name']?.toString(),
    );
  }
}

class InterventionState {
  final int id;
  final String name;
  final String? color;
  final String? translatedName;

  InterventionState({
    required this.id,
    required this.name,
    this.color,
    this.translatedName,
  });

  factory InterventionState.fromJson(Map<String, dynamic> json) {
    return InterventionState(
      id: json['id'] ?? 0,
      name: json['name']?.toString() ?? '',
      color: json['color']?.toString(),
      translatedName: json['translated_name']?.toString(),
    );
  }
}

class InterventionType {
  final int id;
  final String name;
  final String? color;
  final String? description;
  final String? translatedName;

  InterventionType({
    required this.id,
    required this.name,
    this.color,
    this.description,
    this.translatedName,
  });

  factory InterventionType.fromJson(Map<String, dynamic> json) {
    return InterventionType(
      id: json['id'] ?? 0,
      name: json['name']?.toString() ?? '',
      color: json['color']?.toString(),
      description: json['description']?.toString(),
      translatedName: json['translated_name']?.toString(),
    );
  }
}

class InterventionSeverity {
  final int id;
  final String name;
  final String? color;
  final String? description;
  final String? translatedName;

  InterventionSeverity({
    required this.id,
    required this.name,
    this.color,
    this.description,
    this.translatedName,
  });

  factory InterventionSeverity.fromJson(Map<String, dynamic> json) {
    return InterventionSeverity(
      id: json['id'] ?? 0,
      name: json['name']?.toString() ?? '',
      color: json['color']?.toString(),
      description: json['description']?.toString(),
      translatedName: json['translated_name']?.toString(),
    );
  }
}

class InterventionClient {
  final int id;
  final String? raisonSociale;
  final String? adresse1;
  final String? ville;
  final String? codePostal;
  final String? pays;
  final String? fullAddress;

  InterventionClient({
    required this.id,
    this.raisonSociale,
    this.adresse1,
    this.ville,
    this.codePostal,
    this.pays,
    this.fullAddress,
  });

  factory InterventionClient.fromJson(Map<String, dynamic> json) {
    return InterventionClient(
      id: json['id'] ?? 0,
      raisonSociale: json['raison_sociale']?.toString(),
      adresse1: json['adresse_1']?.toString(),
      ville: json['ville']?.toString(),
      codePostal: json['code_postal']?.toString(),
      pays: json['pays']?.toString(),
      fullAddress: json['full_address']?.toString(),
    );
  }
}

class Intervention {
  final int id;
  final String subject;
  final String description;
  final String statusName;
  final String stateName;
  final String typeName;
  final String? severityName;
  final String? priority;
  final String? criticityInternal;
  final String? criticityExternal;
  final bool isVisibleToClient;
  final bool isPlanned;
  final String? createdAt;
  final String? updatedAt;
  final String? interventionDate;
  final String? endDate;
  final int? estimatedDuration;
  
  final InterventionStatus? status;
  final InterventionState? state;
  final InterventionType? type;
  final InterventionSeverity? severity;
  final InterventionClient? client;
  final List<User> assignedUsers;

  Intervention({
    required this.id,
    required this.subject,
    required this.description,
    required this.statusName,
    required this.stateName,
    required this.typeName,
    this.severityName,
    this.priority,
    this.criticityInternal,
    this.criticityExternal,
    this.isVisibleToClient = true,
    this.isPlanned = false,
    this.createdAt,
    this.updatedAt,
    this.interventionDate,
    this.endDate,
    this.estimatedDuration,
    this.status,
    this.state,
    this.type,
    this.severity,
    this.client,
    this.assignedUsers = const [],
  });

  // Alias for backward compatibility
  String? get plannedDate => interventionDate;
  String? get clientName => client?.raisonSociale;
  String? get clientAddress => client?.fullAddress;

  factory Intervention.fromJson(Map<String, dynamic> json) {
    var users = json['assigned_users'] as List? ?? [];
    List<User> assignedUsers = users
        .whereType<Map<String, dynamic>>()
        .map((u) => User.fromJson(u))
        .toList();

    return Intervention(
      id: json['id'] ?? 0,
      subject: json['subject']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      statusName: json['status_name']?.toString() ?? '',
      stateName: json['state_name']?.toString() ?? '',
      typeName: json['type_name']?.toString() ?? '',
      severityName: json['severity_name']?.toString(),
      priority: json['priority']?.toString(),
      criticityInternal: json['criticity_internal']?.toString(),
      criticityExternal: json['criticity_external']?.toString(),
      isVisibleToClient: json['is_visible_to_client'] ?? true,
      isPlanned: json['is_planned'] ?? false,
      createdAt: json['created_at']?.toString(),
      updatedAt: json['updated_at']?.toString(),
      interventionDate: (json['intervention_date'] ?? json['planned_date_formatted'] ?? json['planned_date'])?.toString(),
      endDate: json['end_date']?.toString(),
      estimatedDuration: json['estimated_duration'] is int
          ? json['estimated_duration']
          : int.tryParse(json['estimated_duration']?.toString() ?? ''),
      status: json['status'] != null ? InterventionStatus.fromJson(json['status']) : null,
      state: json['state'] != null ? InterventionState.fromJson(json['state']) : null,
      type: json['type'] != null ? InterventionType.fromJson(json['type']) : null,
      severity: json['severity'] != null ? InterventionSeverity.fromJson(json['severity']) : null,
      client: json['client'] != null ? InterventionClient.fromJson(json['client']) : null,
      assignedUsers: assignedUsers,
    );
  }
}

class PaginatedInterventions {
  final List<Intervention> data;
  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;
  final String? nextPageUrl;
  final String? prevPageUrl;

  PaginatedInterventions({
    required this.data,
    required this.currentPage,
    required this.lastPage,
    required this.perPage,
    required this.total,
    this.nextPageUrl,
    this.prevPageUrl,
  });

  factory PaginatedInterventions.fromJson(Map<String, dynamic> json) {
    var list = json['data'] as List? ?? [];
    return PaginatedInterventions(
      data: list.map((i) => Intervention.fromJson(i)).toList(),
      currentPage: json['current_page'] ?? 1,
      lastPage: json['last_page'] ?? 1,
      perPage: json['per_page'] ?? 15,
      total: json['total'] ?? 0,
      nextPageUrl: json['next_page_url'],
      prevPageUrl: json['prev_page_url'],
    );
  }
}
