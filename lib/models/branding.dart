class Branding {
  final String appName;
  final String? logoUrl;
  final String? primaryColor;
  final String? secondaryColor;

  Branding({
    required this.appName,
    this.logoUrl,
    this.primaryColor,
    this.secondaryColor,
  });

  factory Branding.fromJson(Map<String, dynamic> json) {
    return Branding(
      appName: json['app_name'] ?? 'Novalyo360',
      logoUrl: json['logo_url'],
      primaryColor: json['primary_color'],
      secondaryColor: json['secondary_color'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'app_name': appName,
      'logo_url': logoUrl,
      'primary_color': primaryColor,
      'secondary_color': secondaryColor,
    };
  }
}
