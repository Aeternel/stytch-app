import '../../features/closet/model/closet_profile.dart';
import '../../features/events/model/runway_event.dart';
import '../../features/feed/model/feed_stitch.dart';
import '../../features/notifications/model/app_notification.dart';
import '../../features/racks/model/rack_collection.dart';
import '../../shared/model/closet_brief.dart';
import '../../shared/model/event_brief.dart';
import '../../shared/model/media_brief.dart';
import '../../shared/model/patch_brief.dart';

abstract final class DemoData {
  static List<FeedStitch> feed() {
    final closet = ClosetBrief(
      id: 7,
      username: 'anaya.fit',
      displayName: 'Anaya Rao',
      avatarUrl: '',
    );
    final secondCloset = ClosetBrief(
      id: 9,
      username: 'darkmodefits',
      displayName: 'Ishaan Vale',
      avatarUrl: '',
    );

    return [
      FeedStitch(
        id: 1,
        caption:
            'Razor-sharp black layers for the midnight thread. Campus core, but louder.',
        closet: closet,
        media: const [
          MediaBrief(
            id: 1,
            url: '',
            thumbnailUrl: '',
            width: 1080,
            height: 1350,
          ),
        ],
        patches: const [
          PatchBrief(
            id: 1,
            name: 'Campus Heat',
            slug: 'campus-heat',
            colorHex: '#48C8E8',
          ),
          PatchBrief(
            id: 2,
            name: 'All Black',
            slug: 'all-black',
            colorHex: '#F0A45B',
          ),
        ],
        eventPreview: EventBrief(
          id: 1,
          title: 'Weekly Runway: Neon After Dark',
          slug: 'weekly-runway-neon-after-dark',
          eventType: 'weekly_runway',
          status: 'voting',
          startsAt: DateTime.now().subtract(const Duration(days: 1)),
          endsAt: DateTime.now().add(const Duration(days: 2)),
        ),
        likeCount: 812,
        saveCount: 273,
        commentCount: 54,
        shareCount: 29,
        viewCount: 4380,
        hasLiked: true,
        hasSaved: true,
      ),
      FeedStitch(
        id: 2,
        caption:
            'Oversized trench, chrome hoops, zero softness. Just pressure.',
        closet: secondCloset,
        media: const [
          MediaBrief(
            id: 2,
            url: '',
            thumbnailUrl: '',
            width: 1080,
            height: 1350,
          ),
        ],
        patches: const [
          PatchBrief(
            id: 3,
            name: 'Oversized Era',
            slug: 'oversized-era',
            colorHex: '#8B6CD8',
          ),
          PatchBrief(
            id: 4,
            name: 'Street Ritual',
            slug: 'street-ritual',
            colorHex: '#E888B0',
          ),
        ],
        eventPreview: null,
        likeCount: 521,
        saveCount: 131,
        commentCount: 33,
        shareCount: 18,
        viewCount: 2910,
        hasLiked: false,
        hasSaved: false,
      ),
    ];
  }

  static ClosetProfile closet() {
    return const ClosetProfile(
      id: 1,
      username: 'kshitij',
      displayName: 'Kshitij Moghe',
      pronouns: 'he/him',
      bio:
          'Building sharp silhouettes, weekly rotations, and loud little culture moments.',
      locationLabel: 'Hyderabad',
      avatarUrl: '',
      bannerUrl: '',
      totalDrops: 48,
      totalLikesReceived: 6480,
      totalSavesReceived: 1332,
      totalViewsReceived: 24550,
      followerCount: 982,
      followingCount: 244,
      topPatches: [
        PatchBrief(
          id: 1,
          name: 'Clean Fit',
          slug: 'clean-fit',
          colorHex: '#48C8E8',
        ),
        PatchBrief(
          id: 2,
          name: 'Campus Heat',
          slug: 'campus-heat',
          colorHex: '#F0A45B',
        ),
        PatchBrief(
          id: 3,
          name: 'Main Character',
          slug: 'main-character',
          colorHex: '#E888B0',
        ),
      ],
    );
  }

  static List<RackCollection> racks() {
    return const [
      RackCollection(
        id: 1,
        name: 'Saved',
        slug: 'saved',
        description: 'Hard references and instant repost energy.',
        visibility: 'private',
        stitchCount: 19,
        items: [
          RackPreviewItem(
            id: 11,
            stitchId: 1,
            caption: 'Neon trench cut',
            viewCount: 1840,
            thumbnailUrl: '',
          ),
          RackPreviewItem(
            id: 12,
            stitchId: 2,
            caption: 'Grey knit with steel accessories',
            viewCount: 1210,
            thumbnailUrl: '',
          ),
          RackPreviewItem(
            id: 13,
            stitchId: 3,
            caption: 'Monsoon monochrome',
            viewCount: 980,
            thumbnailUrl: '',
          ),
        ],
      ),
      RackCollection(
        id: 2,
        name: 'Try Later',
        slug: 'try-later',
        description: 'Fits to steal when the timing is right.',
        visibility: 'private',
        stitchCount: 11,
        items: [
          RackPreviewItem(
            id: 21,
            stitchId: 4,
            caption: 'Library noir layers',
            viewCount: 760,
            thumbnailUrl: '',
          ),
          RackPreviewItem(
            id: 22,
            stitchId: 5,
            caption: 'Airport minimal with heavy boots',
            viewCount: 640,
            thumbnailUrl: '',
          ),
        ],
      ),
    ];
  }

  static List<RunwayEvent> events() {
    return [
      RunwayEvent(
        id: 1,
        title: 'Weekly Runway: Neon After Dark',
        slug: 'weekly-runway-neon-after-dark',
        description: 'One drop. One statement. Make the dark hum.',
        eventType: 'weekly_runway',
        status: 'voting',
        visibility: 'public',
        coverImageUrl: '',
        startsAt: DateTime.now().subtract(const Duration(days: 1)),
        endsAt: DateTime.now().add(const Duration(days: 2)),
        leaderboard: const [
          'anaya.fit',
          'kshitij',
          'darkmodefits',
          'sareestreet',
        ],
      ),
      RunwayEvent(
        id: 2,
        title: 'Flash Runway: Airport Fit',
        slug: 'flash-runway-airport-fit',
        description: '24 hours of movement, luxury, and carry-on arrogance.',
        eventType: 'flash_event',
        status: 'accepting_submissions',
        visibility: 'public',
        coverImageUrl: '',
        startsAt: DateTime.now(),
        endsAt: DateTime.now().add(const Duration(days: 1)),
        leaderboard: const ['maincharacter', 'runwaydust'],
      ),
    ];
  }

  static List<AppNotification> notifications() {
    return [
      AppNotification(
        id: 1,
        type: 'like',
        isRead: false,
        metadata: const {'message': 'Anaya liked your Drop "Midnight thread".'},
        createdAt: DateTime.now().subtract(const Duration(minutes: 8)),
      ),
      AppNotification(
        id: 2,
        type: 'event_result',
        isRead: true,
        metadata: const {
          'message':
              'Weekly Runway voting closes tonight. You are in the top 10.',
        },
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      ),
    ];
  }
}
