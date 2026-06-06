class RackPreviewItem {
  const RackPreviewItem({
    required this.id,
    required this.stitchId,
    required this.caption,
    required this.viewCount,
    required this.thumbnailUrl,
  });

  final int id;
  final int stitchId;
  final String caption;
  final int viewCount;
  final String thumbnailUrl;

  factory RackPreviewItem.fromJson(Map<String, dynamic> json) {
    return RackPreviewItem(
      id: json['id'] as int? ?? 0,
      stitchId: json['stitch_id'] as int? ?? 0,
      caption: json['stitch_caption'] as String? ?? '',
      viewCount: json['stitch_view_count'] as int? ?? 0,
      thumbnailUrl: json['stitch_thumbnail_url'] as String? ?? '',
    );
  }
}

class RackCollection {
  const RackCollection({
    required this.id,
    required this.name,
    required this.slug,
    required this.description,
    required this.visibility,
    required this.stitchCount,
    required this.items,
  });

  final int id;
  final String name;
  final String slug;
  final String description;
  final String visibility;
  final int stitchCount;
  final List<RackPreviewItem> items;

  List<String> get previewCaptions => items
      .map((item) => item.caption)
      .where((value) => value.isNotEmpty)
      .toList();

  String get coverImageUrl {
    for (final item in items) {
      if (item.thumbnailUrl.isNotEmpty) {
        return item.thumbnailUrl;
      }
    }
    return '';
  }

  bool get isPublic => visibility == 'public';

  factory RackCollection.fromJson(Map<String, dynamic> json) {
    return RackCollection(
      id: json['id'] as int? ?? 0,
      name: json['name'] as String? ?? '',
      slug: json['slug'] as String? ?? '',
      description: json['description'] as String? ?? '',
      visibility: json['visibility'] as String? ?? 'private',
      stitchCount: json['stitch_count'] as int? ?? 0,
      items: ((json['items'] as List<dynamic>?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(RackPreviewItem.fromJson)
          .toList(),
    );
  }
}
