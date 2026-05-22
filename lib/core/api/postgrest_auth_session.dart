class PostgrestAuthSession {
  final String accessToken;
  final String refreshToken;
  final int expiresIn;

  const PostgrestAuthSession({
    required this.accessToken,
    required this.refreshToken,
    required this.expiresIn,
  });

  factory PostgrestAuthSession.fromMap(Map<String, dynamic> map) {
    return PostgrestAuthSession(
      accessToken: (map['access_token'] ?? '').toString(),
      refreshToken: (map['refresh_token'] ?? '').toString(),
      expiresIn: int.tryParse((map['expires_in'] ?? 0).toString()) ?? 0,
    );
  }
}
