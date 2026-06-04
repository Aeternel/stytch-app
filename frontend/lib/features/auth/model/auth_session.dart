class AuthSession {
  const AuthSession({
    required this.accessToken,
    required this.refreshToken,
    required this.username,
  });

  final String accessToken;
  final String refreshToken;
  final String username;

  factory AuthSession.fromJson(Map<String, dynamic> json) {
    final tokens = (json['tokens'] as Map<String, dynamic>?) ?? json;
    final user = (json['user'] as Map<String, dynamic>?) ?? const {};
    return AuthSession(
      accessToken:
          tokens['access'] as String? ?? tokens['accessToken'] as String? ?? '',
      refreshToken:
          tokens['refresh'] as String? ??
          tokens['refreshToken'] as String? ??
          '',
      username:
          user['username'] as String? ?? json['username'] as String? ?? '',
    );
  }
}
