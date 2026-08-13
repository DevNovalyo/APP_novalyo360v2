class LookupItem {
  final int id;
  final String name;

  LookupItem({required this.id, required this.name});

  factory LookupItem.fromJson(Map<String, dynamic> json) {
    return LookupItem(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
    );
  }
}

class LookupsData {
  final List<LookupItem> issueTypes;
  final List<LookupItem> categories;
  final List<LookupItem> criticities;
  final List<LookupItem> clients;

  LookupsData({
    this.issueTypes = const [],
    this.categories = const [],
    this.criticities = const [],
    this.clients = const [],
  });

  factory LookupsData.fromJson(Map<String, dynamic> json) {
    var types = json['issue_types'] as List? ?? [];
    var cats = json['categories'] as List? ?? [];
    var crits = json['criticities'] as List? ?? [];
    var cls = json['clients'] as List? ?? [];

    return LookupsData(
      issueTypes: types.map((e) => LookupItem.fromJson(e)).toList(),
      categories: cats.map((e) => LookupItem.fromJson(e)).toList(),
      criticities: crits.map((e) => LookupItem.fromJson(e)).toList(),
      clients: cls.map((e) => LookupItem.fromJson(e)).toList(),
    );
  }
}
