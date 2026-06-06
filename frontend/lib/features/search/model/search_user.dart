class SearchUser {
  const SearchUser({
    required this.id,
    required this.username,
    required this.displayName,
    required this.pronouns,
    required this.bio,
    required this.avatarUrl,
  });

  final int id;
  final String username;
  final String displayName;
  final String pronouns;
  final String bio;
  final String avatarUrl;

  factory SearchUser.fromJson(Map<String, dynamic> json) {
    return SearchUser(
      id: json['id'] as int? ?? 0,
      username: json['username'] as String? ?? '',
      displayName: json['display_name'] as String? ?? '',
      pronouns: json['pronouns'] as String? ?? '',
      bio: json['bio'] as String? ?? '',
      avatarUrl: json['avatar_url'] as String? ?? '',
    );
  }
}
