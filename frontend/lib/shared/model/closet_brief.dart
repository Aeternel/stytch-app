class ClosetBrief {
  const ClosetBrief({
    required this.id,
    required this.username,
    required this.displayName,
    required this.avatarUrl,
  });

  final int id;
  final String username;
  final String displayName;
  final String avatarUrl;

  factory ClosetBrief.fromJson(Map<String, dynamic> json) {
    return ClosetBrief(
      id: json['id'] as int? ?? 0,
      username: json['username'] as String? ?? '',
      displayName:
          json['display_name'] as String? ??
          json['displayName'] as String? ??
          '',
      avatarUrl: json['avatar_url'] as String? ?? '',
    );
  }
}
