import '../../../shared/model/closet_brief.dart';
import '../../../shared/model/event_brief.dart';
import '../../../shared/model/media_brief.dart';
import '../../../shared/model/patch_brief.dart';

class FeedStitch {
  const FeedStitch({
    required this.id,
    required this.caption,
    required this.closet,
    required this.media,
    required this.patches,
    required this.eventPreview,
    required this.likeCount,
    required this.saveCount,
    required this.commentCount,
    required this.shareCount,
    required this.viewCount,
    required this.hasLiked,
    required this.hasSaved,
  });

  final int id;
  final String caption;
  final ClosetBrief closet;
  final List<MediaBrief> media;
  final List<PatchBrief> patches;
  final EventBrief? eventPreview;
  final int likeCount;
  final int saveCount;
  final int commentCount;
  final int shareCount;
  final int viewCount;
  final bool hasLiked;
  final bool hasSaved;

  FeedStitch copyWith({
    String? caption,
    ClosetBrief? closet,
    List<MediaBrief>? media,
    List<PatchBrief>? patches,
    EventBrief? eventPreview,
    int? likeCount,
    int? saveCount,
    int? commentCount,
    int? shareCount,
    int? viewCount,
    bool? hasLiked,
    bool? hasSaved,
  }) {
    return FeedStitch(
      id: id,
      caption: caption ?? this.caption,
      closet: closet ?? this.closet,
      media: media ?? this.media,
      patches: patches ?? this.patches,
      eventPreview: eventPreview ?? this.eventPreview,
      likeCount: likeCount ?? this.likeCount,
      saveCount: saveCount ?? this.saveCount,
      commentCount: commentCount ?? this.commentCount,
      shareCount: shareCount ?? this.shareCount,
      viewCount: viewCount ?? this.viewCount,
      hasLiked: hasLiked ?? this.hasLiked,
      hasSaved: hasSaved ?? this.hasSaved,
    );
  }

  factory FeedStitch.fromJson(Map<String, dynamic> json) {
    final counts = (json['counts'] as Map<String, dynamic>?) ?? const {};
    final viewerState =
        (json['viewer_state'] as Map<String, dynamic>?) ?? const {};
    return FeedStitch(
      id: json['id'] as int? ?? 0,
      caption: json['caption'] as String? ?? '',
      closet: ClosetBrief.fromJson(
        (json['closet'] as Map<String, dynamic>?) ?? const {},
      ),
      media: ((json['media'] as List<dynamic>?) ?? const [])
          .map((item) => MediaBrief.fromJson(item as Map<String, dynamic>))
          .toList(),
      patches: ((json['patches'] as List<dynamic>?) ?? const [])
          .map((item) => PatchBrief.fromJson(item as Map<String, dynamic>))
          .toList(),
      eventPreview: json['event_preview'] == null
          ? null
          : EventBrief.fromJson(json['event_preview'] as Map<String, dynamic>),
      likeCount: counts['likes'] as int? ?? json['like_count'] as int? ?? 0,
      saveCount: counts['saves'] as int? ?? json['save_count'] as int? ?? 0,
      commentCount:
          counts['comments'] as int? ?? json['comment_count'] as int? ?? 0,
      shareCount: counts['shares'] as int? ?? json['share_count'] as int? ?? 0,
      viewCount: counts['views'] as int? ?? json['view_count'] as int? ?? 0,
      hasLiked: viewerState['has_liked'] as bool? ?? false,
      hasSaved: viewerState['has_saved'] as bool? ?? false,
    );
  }
}
