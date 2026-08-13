class VpVisitStatus {
  final int id;
  final String name;
  final String? color;
  final String? textColor;
  final bool isPending;
  final bool isClosed;
  final String? translatedName;

  VpVisitStatus({
    required this.id,
    required this.name,
    this.color,
    this.textColor,
    this.isPending = false,
    this.isClosed = false,
    this.translatedName,
  });

  factory VpVisitStatus.fromJson(Map<String, dynamic> json) {
    return VpVisitStatus(
      id: json['id'] ?? 0,
      name: json['name']?.toString() ?? '',
      color: json['color']?.toString(),
      textColor: json['text_color']?.toString(),
      isPending: json['is_pending'] ?? false,
      isClosed: json['is_closed'] ?? false,
      translatedName: json['translated_name']?.toString(),
    );
  }
}

class VpVisitClient {
  final int id;
  final String? raisonSociale;
  final String? fullAddress;
  final String? city;

  VpVisitClient({
    required this.id,
    this.raisonSociale,
    this.fullAddress,
    this.city,
  });

  factory VpVisitClient.fromJson(Map<String, dynamic> json) {
    return VpVisitClient(
      id: json['id'] ?? 0,
      raisonSociale: json['raison_sociale']?.toString(),
      fullAddress: json['full_address']?.toString(),
      city: json['city']?.toString(),
    );
  }
}

class VpVisit {
  final int id;
  final String? interventionDate;
  final String? plannedDateFormatted;
  final String? toBePlannedBefore;
  final String? toBePlannedBeforeFormatted;
  final bool isPlanned;
  final VpVisitStatus? status;
  final VpVisitClient? client;
  final String? pdfUrl;
  final String? notes; // Kept for backward compatibility if needed, though not in example JSON

  VpVisit({
    required this.id,
    this.interventionDate,
    this.plannedDateFormatted,
    this.toBePlannedBefore,
    this.toBePlannedBeforeFormatted,
    this.isPlanned = false,
    this.status,
    this.client,
    this.pdfUrl,
    this.notes,
  });

  String get statusName => status?.translatedName ?? status?.name ?? 'Unknown';
  String? get visitDate => interventionDate ?? toBePlannedBefore;

  factory VpVisit.fromJson(Map<String, dynamic> json) {
    return VpVisit(
      id: json['id'] is int ? json['id'] : (int.tryParse(json['id'].toString()) ?? 0),
      interventionDate: json['intervention_date']?.toString(),
      plannedDateFormatted: json['planned_date_formatted']?.toString(),
      toBePlannedBefore: json['to_be_planned_before']?.toString(),
      toBePlannedBeforeFormatted: json['to_be_planned_before_formatted']?.toString(),
      isPlanned: json['is_planned'] ?? false,
      status: json['status'] != null ? VpVisitStatus.fromJson(json['status']) : null,
      client: json['client'] != null ? VpVisitClient.fromJson(json['client']) : null,
      pdfUrl: json['pdf_url']?.toString(),
      notes: json['notes']?.toString(),
    );
  }
}

class PaginatedVpVisits {
  final List<VpVisit> data;
  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;
  final String? nextPageUrl;
  final String? prevPageUrl;

  PaginatedVpVisits({
    required this.data,
    required this.currentPage,
    required this.lastPage,
    required this.perPage,
    required this.total,
    this.nextPageUrl,
    this.prevPageUrl,
  });

  factory PaginatedVpVisits.fromJson(Map<String, dynamic> json) {
    var list = json['data'] as List? ?? [];
    return PaginatedVpVisits(
      data: list.map((i) => VpVisit.fromJson(i)).toList(),
      currentPage: json['current_page'] ?? 1,
      lastPage: json['last_page'] ?? 1,
      perPage: json['per_page'] ?? 15,
      total: json['total'] ?? 0,
      nextPageUrl: json['next_page_url'],
      prevPageUrl: json['prev_page_url'],
    );
  }
}
