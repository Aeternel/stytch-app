class AppNotification {
  const AppNotification({
    required this.id,
    required this.type,
    required this.isRead,
    required this.metadata,
    required this.createdAt,
  });

  final int id;
  final String type;
  final bool isRead;
  final Map<String, dynamic> metadata;
  final DateTime? createdAt;

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: json['id'] as int? ?? 0,
      type: json['type'] as String? ?? '',
      isRead: json['is_read'] as bool? ?? false,
      metadata: (json['metadata'] as Map<String, dynamic>?) ?? const {},
      createdAt: DateTime.tryParse(json['created_at'] as String? ?? ''),
    );
  }
}
