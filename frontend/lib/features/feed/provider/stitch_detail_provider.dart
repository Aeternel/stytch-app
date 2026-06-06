import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../model/feed_stitch.dart';
import '../repo/feed_repository.dart';

final stitchDetailProvider = FutureProvider.autoDispose.family<FeedStitch, int>(
  (ref, stitchId) {
    return ref.watch(feedRepositoryProvider).fetchStitchById(stitchId);
  },
);
