import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../feed/model/feed_stitch.dart';
import '../model/closet_profile.dart';
import '../repo/closet_repository.dart';

part 'closet_provider.g.dart';

@riverpod
Future<ClosetProfile> myCloset(Ref ref) {
  return ref.watch(closetRepositoryProvider).fetchMyCloset();
}

@riverpod
Future<List<FeedStitch>> myClosetPosts(Ref ref) {
  return ref.watch(closetRepositoryProvider).fetchMyPosts();
}
