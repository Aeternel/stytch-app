class MediaBrief {
  const MediaBrief({
    required this.id,
    required this.url,
    required this.thumbnailUrl,
    required this.width,
    required this.height,
  });

  final int id;
  final String url;
  final String thumbnailUrl;
  final int width;
  final int height;

  factory MediaBrief.fromJson(Map<String, dynamic> json) {
    return MediaBrief(
      id: json['id'] as int? ?? 0,
      url: json['processed_url'] as String? ?? '',
      thumbnailUrl: json['thumbnail_url'] as String? ?? '',
      width: json['width'] as int? ?? 0,
      height: json['height'] as int? ?? 0,
    );
  }
}
