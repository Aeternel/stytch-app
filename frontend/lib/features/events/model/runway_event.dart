class RunwayEvent {
  const RunwayEvent({
    required this.id,
    required this.title,
    required this.slug,
    required this.description,
    required this.eventType,
    required this.status,
    required this.visibility,
    required this.coverImageUrl,
    required this.startsAt,
    required this.endsAt,
    required this.leaderboard,
  });

  final int id;
  final String title;
  final String slug;
  final String description;
  final String eventType;
  final String status;
  final String visibility;
  final String coverImageUrl;
  final DateTime? startsAt;
  final DateTime? endsAt;
  final List<String> leaderboard;

  factory RunwayEvent.fromJson(Map<String, dynamic> json) {
    return RunwayEvent(
      id: json['id'] as int? ?? 0,
      title: json['title'] as String? ?? '',
      slug: json['slug'] as String? ?? '',
      description: json['description'] as String? ?? '',
      eventType: json['event_type'] as String? ?? '',
      status: json['status'] as String? ?? '',
      visibility: json['visibility'] as String? ?? '',
      coverImageUrl: json['cover_image_url'] as String? ?? '',
      startsAt: DateTime.tryParse(json['starts_at'] as String? ?? ''),
      endsAt: DateTime.tryParse(json['ends_at'] as String? ?? ''),
      leaderboard: ((json['leaderboard'] as List<dynamic>?) ?? const [])
          .map((item) => item.toString())
          .toList(),
    );
  }
}
