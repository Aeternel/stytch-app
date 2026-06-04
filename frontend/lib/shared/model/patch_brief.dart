class PatchBrief {
  const PatchBrief({
    required this.id,
    required this.name,
    required this.slug,
    required this.colorHex,
  });

  final int id;
  final String name;
  final String slug;
  final String colorHex;

  factory PatchBrief.fromJson(Map<String, dynamic> json) {
    return PatchBrief(
      id: json['id'] as int? ?? 0,
      name: json['name'] as String? ?? '',
      slug: json['slug'] as String? ?? '',
      colorHex: json['color'] as String? ?? '',
    );
  }
}
