import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/config/build_config.dart';
import '../../../core/network/base_repository.dart';
import '../../../core/utils/demo_data.dart';
import '../model/feed_stitch.dart';

part 'feed_repository.g.dart';

class FeedRepository extends BaseRepository {
  FeedRepository(super.ref);

  Future<List<FeedStitch>> fetchExplore() {
    return guard(
      request: () async {
        final response = await dio.get(ApiPaths.feedExplore);
        return unwrapResults(response.data)
            .map((item) => FeedStitch.fromJson(item as Map<String, dynamic>))
            .toList();
      },
      fallback: DemoData.feed,
    );
  }

  Future<List<FeedStitch>> fetchFollowing() {
    return guard(
      request: () async {
        final response = await dio.get(ApiPaths.feedFollowing);
        return unwrapResults(response.data)
            .map((item) => FeedStitch.fromJson(item as Map<String, dynamic>))
            .toList();
      },
      fallback: DemoData.feed,
    );
  }
}

@riverpod
FeedRepository feedRepository(Ref ref) => FeedRepository(ref);
