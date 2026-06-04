class RackCollection {
  const RackCollection({
    required this.id,
    required this.name,
    required this.slug,
    required this.description,
    required this.visibility,
    required this.stitchCount,
    required this.previewCaptions,
  });

  final int id;
  final String name;
  final String slug;
  final String description;
  final String visibility;
  final int stitchCount;
  final List<String> previewCaptions;

  factory RackCollection.fromJson(Map<String, dynamic> json) {
    return RackCollection(
      id: json['id'] as int? ?? 0,
      name: json['name'] as String? ?? '',
      slug: json['slug'] as String? ?? '',
      description: json['description'] as String? ?? '',
      visibility: json['visibility'] as String? ?? 'private',
      stitchCount: json['stitch_count'] as int? ?? 0,
      previewCaptions: ((json['items'] as List<dynamic>?) ?? const [])
          .map(
            (item) =>
                (item as Map<String, dynamic>)['stitch_caption'] as String? ??
                '',
          )
          .where((value) => value.isNotEmpty)
          .toList(),
    );
  }
}
