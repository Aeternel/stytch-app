import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/config/build_config.dart';
import '../../../core/network/base_repository.dart';
import '../../../core/utils/demo_data.dart';
import '../../feed/model/feed_stitch.dart';
import '../model/closet_profile.dart';

part 'closet_repository.g.dart';

class ClosetRepository extends BaseRepository {
  ClosetRepository(super.ref);

  Future<ClosetProfile> fetchMyCloset() {
    return guard(
      request: () async {
        final response = await dio.get(ApiPaths.closetMe);
        return ClosetProfile.fromJson(asMap(response.data));
      },
      fallback: DemoData.closet,
    );
  }

  Future<List<FeedStitch>> fetchMyPosts() {
    return guard(
      request: () async {
        final response = await dio.get(ApiPaths.stitches);
        return unwrapResults(response.data)
            .map((item) => FeedStitch.fromJson(item as Map<String, dynamic>))
            .toList();
      },
      fallback: DemoData.feed,
    );
  }
}

@riverpod
ClosetRepository closetRepository(Ref ref) => ClosetRepository(ref);
