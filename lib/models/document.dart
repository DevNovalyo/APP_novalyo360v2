class ClientDocument {
  final int id;
  final String name;
  final String? fileSize;
  final String? downloadUrl;

  ClientDocument({
    required this.id,
    required this.name,
    this.fileSize,
    this.downloadUrl,
  });

  factory ClientDocument.fromJson(Map<String, dynamic> json) {
    return ClientDocument(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      fileSize: json['file_size_formatted'] ?? json['file_size'],
      downloadUrl: json['download_url'],
    );
  }
}
