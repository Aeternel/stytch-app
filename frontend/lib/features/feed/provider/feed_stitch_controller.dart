import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../model/feed_stitch.dart';
import '../repo/feed_repository.dart';

class FeedStitchState {
  const FeedStitchState({
    required this.stitch,
    this.isLikePending = false,
    this.isSavePending = false,
  });

  final FeedStitch stitch;
  final bool isLikePending;
  final bool isSavePending;

  FeedStitchState copyWith({
    FeedStitch? stitch,
    bool? isLikePending,
    bool? isSavePending,
  }) {
    return FeedStitchState(
      stitch: stitch ?? this.stitch,
      isLikePending: isLikePending ?? this.isLikePending,
      isSavePending: isSavePending ?? this.isSavePending,
    );
  }
}

class FeedStitchController extends FamilyNotifier<FeedStitchState, FeedStitch> {
  @override
  FeedStitchState build(FeedStitch arg) => FeedStitchState(stitch: arg);

  Future<bool> ensureLiked() async {
    if (state.stitch.hasLiked) {
      return true;
    }
    return toggleLike(forceLike: true);
  }

  Future<bool> toggleLike({bool forceLike = false}) async {
    if (state.isLikePending) {
      return state.stitch.hasLiked;
    }

    final previous = state;
    final nextLiked = forceLike ? true : !previous.stitch.hasLiked;
    if (nextLiked == previous.stitch.hasLiked && !forceLike) {
      return previous.stitch.hasLiked;
    }

    state = previous.copyWith(
      stitch: previous.stitch.copyWith(
        hasLiked: nextLiked,
        likeCount: _nextCount(
          previous.stitch.likeCount,
          delta: nextLiked ? 1 : -1,
        ),
      ),
      isLikePending: true,
    );

    try {
      await ref
          .read(feedRepositoryProvider)
          .toggleLike(
            stitchId: previous.stitch.id,
            currentlyLiked: previous.stitch.hasLiked,
            forceLike: forceLike,
          );
      state = state.copyWith(isLikePending: false);
      return nextLiked;
    } catch (_) {
      state = previous;
      rethrow;
    }
  }

  Future<bool> saveToRack({int? rackId}) async {
    if (state.isSavePending) {
      return state.stitch.hasSaved;
    }

    final previous = state;
    state = previous.copyWith(
      stitch: previous.stitch.copyWith(
        hasSaved: true,
        saveCount: _nextCount(
          previous.stitch.saveCount,
          delta: previous.stitch.hasSaved ? 0 : 1,
        ),
      ),
      isSavePending: true,
    );

    try {
      await ref
          .read(feedRepositoryProvider)
          .saveToRack(stitchId: previous.stitch.id, rackId: rackId);
      state = state.copyWith(isSavePending: false);
      return true;
    } catch (_) {
      state = previous;
      rethrow;
    }
  }

  Future<bool> removeFromSaved() async {
    if (state.isSavePending || !state.stitch.hasSaved) {
      return state.stitch.hasSaved;
    }

    final previous = state;
    state = previous.copyWith(
      stitch: previous.stitch.copyWith(
        hasSaved: false,
        saveCount: _nextCount(previous.stitch.saveCount, delta: -1),
      ),
      isSavePending: true,
    );

    try {
      await ref
          .read(feedRepositoryProvider)
          .removeFromSaved(previous.stitch.id);
      state = state.copyWith(isSavePending: false);
      return false;
    } catch (_) {
      state = previous;
      rethrow;
    }
  }

  int _nextCount(int current, {required int delta}) {
    final next = current + delta;
    return next < 0 ? 0 : next;
  }
}

final feedStitchControllerProvider =
    NotifierProvider.family<FeedStitchController, FeedStitchState, FeedStitch>(
      FeedStitchController.new,
    );
