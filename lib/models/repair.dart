class RepairEquipment {
  final int id;
  final String name;
  final String reference;
  final String? serialNumber;
  final String? price;

  RepairEquipment({
    required this.id,
    required this.name,
    required this.reference,
    this.serialNumber,
    this.price,
  });

  factory RepairEquipment.fromJson(Map<String, dynamic> json) {
    final eq = json['equipment'] as Map<String, dynamic>? ?? {};
    return RepairEquipment(
      id: json['id'] ?? 0,
      name: eq['name']?.toString() ?? '',
      reference: eq['reference']?.toString() ?? '',
      serialNumber: json['serial_number']?.toString(),
      price: json['price']?.toString(),
    );
  }
}

class Repair {
  final int id;
  final String? notes;
  final String statusName;
  final String createdAt;
  final String? repairCost;
  final String? clientAddress;
  final String? deliveryAddress;
  final String? issueSubject;
  final String? issueDescription;
  final String? clientName;
  final String? translatedType;
  final String? translatedCriticityClient;
  final List<RepairEquipment> equipments;

  Repair({
    required this.id,
    this.notes,
    required this.statusName,
    required this.createdAt,
    this.repairCost,
    this.clientAddress,
    this.deliveryAddress,
    this.issueSubject,
    this.issueDescription,
    this.clientName,
    this.translatedType,
    this.translatedCriticityClient,
    this.equipments = const [],
  });

  factory Repair.fromJson(Map<String, dynamic> json) {
    final printData = json['print_form_data'] as Map<String, dynamic>? ?? {};
    final issue = json['issue'] as Map<String, dynamic>? ?? {};
    final eqList = json['equipment_repairs'] as List? ?? [];

    return Repair(
      id: json['id'] ?? 0,
      notes: json['notes']?.toString(),
      statusName: (json['status_label'] ?? json['status_name'])?.toString() ?? '',
      createdAt: json['created_at']?.toString() ?? '',
      repairCost: json['repair_cost']?.toString(),
      clientAddress: printData['client_address']?.toString(),
      deliveryAddress: printData['delivery_address']?.toString(),
      issueSubject: issue['subject']?.toString(),
      issueDescription: issue['description']?.toString(),
      clientName: issue['client_name']?.toString(),
      translatedType: issue['translated_type']?.toString(),
      translatedCriticityClient: issue['translated_criticity_client']?.toString(),
      equipments: eqList
          .whereType<Map<String, dynamic>>()
          .map((e) => RepairEquipment.fromJson(e))
          .toList(),
    );
  }
}
