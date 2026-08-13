class User {
  final int id;
  final String firstName;
  final String lastName;
  final String name;
  final String email;
  final String? identifier;
  final String? color;
  final bool isClientAdmin;
  final List<int>? clientIds;

  User({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.name,
    required this.email,
    this.identifier,
    this.color,
    required this.isClientAdmin,
    this.clientIds,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id'].toString()) ?? 0,
      firstName: json['first_name']?.toString() ?? '',
      lastName: json['last_name']?.toString() ?? '',
      name: json['name']?.toString() ?? (json['first_name'] != null ? '${json['first_name']} ${json['last_name']}' : ''),
      email: json['email']?.toString() ?? '',
      identifier: json['identifier']?.toString(),
      color: json['color']?.toString(),
      isClientAdmin: json['is_client_admin'] ?? false,
      clientIds: json['client_ids'] != null ? List<int>.from(json['client_ids']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'first_name': firstName,
      'last_name': lastName,
      'name': name,
      'email': email,
      'identifier': identifier,
      'color': color,
      'is_client_admin': isClientAdmin,
      'client_ids': clientIds,
    };
  }

  String get fullName => name.isNotEmpty ? name : '$firstName $lastName'.trim();
}
