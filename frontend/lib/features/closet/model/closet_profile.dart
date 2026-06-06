import '../../../shared/model/patch_brief.dart';

class ClosetProfile {
  const ClosetProfile({
    required this.id,
    required this.username,
    required this.displayName,
    required this.pronouns,
    required this.bio,
    required this.locationLabel,
    required this.avatarUrl,
    required this.bannerUrl,
    required this.totalDrops,
    required this.totalLikesReceived,
    required this.totalSavesReceived,
    required this.totalViewsReceived,
    required this.followerCount,
    required this.followingCount,
    required this.topPatches,
  });

  final int id;
  final String username;
  final String displayName;
  final String pronouns;
  final String bio;
  final String locationLabel;
  final String avatarUrl;
  final String bannerUrl;
  final int totalDrops;
  final int totalLikesReceived;
  final int totalSavesReceived;
  final int totalViewsReceived;
  final int followerCount;
  final int followingCount;
  final List<PatchBrief> topPatches;

  factory ClosetProfile.fromJson(Map<String, dynamic> json) {
    return ClosetProfile(
      id: json['id'] as int? ?? 0,
      username: json['username'] as String? ?? '',
      displayName: json['display_name'] as String? ?? '',
      pronouns: json['pronouns'] as String? ?? '',
      bio: json['bio'] as String? ?? '',
      locationLabel: json['location_label'] as String? ?? '',
      avatarUrl: json['avatar_url'] as String? ?? '',
      bannerUrl: json['banner_url'] as String? ?? '',
      totalDrops: json['total_drops'] as int? ?? 0,
      totalLikesReceived: json['total_likes_received'] as int? ?? 0,
      totalSavesReceived: json['total_saves_received'] as int? ?? 0,
      totalViewsReceived: json['total_views_received'] as int? ?? 0,
      followerCount: json['follower_count'] as int? ?? 0,
      followingCount: json['following_count'] as int? ?? 0,
      topPatches: ((json['top_patches'] as List<dynamic>?) ?? const [])
          .map((item) => PatchBrief.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }
}
