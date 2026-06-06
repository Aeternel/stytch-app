import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/config/build_config.dart';
import '../../../core/network/base_repository.dart';
import '../../../core/utils/demo_data.dart';
import '../model/feed_stitch.dart';

part 'feed_repository.g.dart';

class FeedRepository extends BaseRepository {
  FeedRepository(super.ref);

  int? _savedRackId;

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

  Future<FeedStitch> fetchStitchById(int stitchId) {
    return guard(
      request: () async {
        final response = await dio.get(ApiPaths.stitchDetail(stitchId));
        return FeedStitch.fromJson(asMap(response.data));
      },
      fallback: () async {
        return DemoData.feed().firstWhere(
          (item) => item.id == stitchId,
          orElse: () => DemoData.feed().first,
        );
      },
    );
  }

  Future<void> toggleLike({
    required int stitchId,
    required bool currentlyLiked,
    bool forceLike = false,
  }) async {
    if (forceLike && currentlyLiked) {
      return;
    }

    if (currentlyLiked && !forceLike) {
      await dio.delete(ApiPaths.stitchLike(stitchId));
      return;
    }

    await dio.post(ApiPaths.stitchLike(stitchId));
  }

  Future<void> saveToRack({required int stitchId, int? rackId}) async {
    if (rackId == null) {
      await dio.post(ApiPaths.stitchRack(stitchId));
      return;
    }

    await dio.post(ApiPaths.rackItems(rackId), data: {'stitch': stitchId});
  }

  Future<void> removeFromSaved(int stitchId) async {
    final rackId = await _resolveSavedRackId();
    await dio.delete(ApiPaths.rackItem(rackId, stitchId));
  }

  Future<int> _resolveSavedRackId() async {
    if (_savedRackId != null) {
      return _savedRackId!;
    }

    final response = await dio.get(ApiPaths.racks);
    final racks = unwrapResults(
      response.data,
    ).whereType<Map<String, dynamic>>();
    Map<String, dynamic>? savedRack;
    for (final rack in racks) {
      final name = rack['name'] as String?;
      final slug = rack['slug'] as String?;
      if (name == 'Saved' || (slug?.contains('saved') ?? false)) {
        savedRack = rack;
        break;
      }
    }

    if (savedRack == null || savedRack['id'] == null) {
      throw StateError('Saved rack not found for current user.');
    }

    _savedRackId = savedRack['id'] as int;
    return _savedRackId!;
  }
}

@riverpod
FeedRepository feedRepository(Ref ref) => FeedRepository(ref);
