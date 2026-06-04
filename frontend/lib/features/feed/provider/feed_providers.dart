import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../model/feed_stitch.dart';
import '../repo/feed_repository.dart';

part 'feed_providers.g.dart';

enum FeedLane { explore, following }

@riverpod
class FeedLaneController extends _$FeedLaneController {
  @override
  FeedLane build() => FeedLane.explore;

  void setLane(FeedLane lane) => state = lane;
}

@riverpod
Future<List<FeedStitch>> exploreFeed(Ref ref) {
  return ref.watch(feedRepositoryProvider).fetchExplore();
}

@riverpod
Future<List<FeedStitch>> followingFeed(Ref ref) {
  return ref.watch(feedRepositoryProvider).fetchFollowing();
}
