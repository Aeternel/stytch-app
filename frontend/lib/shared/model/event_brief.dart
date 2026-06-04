class EventBrief {
  const EventBrief({
    required this.id,
    required this.title,
    required this.slug,
    required this.eventType,
    required this.status,
    required this.startsAt,
    required this.endsAt,
  });

  final int id;
  final String title;
  final String slug;
  final String eventType;
  final String status;
  final DateTime? startsAt;
  final DateTime? endsAt;

  factory EventBrief.fromJson(Map<String, dynamic> json) {
    return EventBrief(
      id: json['id'] as int? ?? 0,
      title: json['title'] as String? ?? '',
      slug: json['slug'] as String? ?? '',
      eventType: json['event_type'] as String? ?? '',
      status: json['status'] as String? ?? '',
      startsAt: DateTime.tryParse(json['starts_at'] as String? ?? ''),
      endsAt: DateTime.tryParse(json['ends_at'] as String? ?? ''),
    );
  }
}
