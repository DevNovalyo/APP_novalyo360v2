class AuthToken {
  final String accessToken;
  final String refreshToken;
  final String? locale;

  AuthToken({
    required this.accessToken,
    required this.refreshToken,
    this.locale,
  });

  factory AuthToken.fromJson(Map<String, dynamic> json) {
    return AuthToken(
      accessToken: json['access_token'],
      refreshToken: json['refresh_token'],
      locale: json['locale'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'access_token': accessToken,
      'refresh_token': refreshToken,
      'locale': locale,
    };
  }
}
