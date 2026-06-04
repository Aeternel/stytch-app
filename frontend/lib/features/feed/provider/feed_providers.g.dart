// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'feed_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$exploreFeedHash() => r'3b56bfffbf348f375fbbc73a16ce387abd06a24c';

/// See also [exploreFeed].
@ProviderFor(exploreFeed)
final exploreFeedProvider =
    AutoDisposeFutureProvider<List<FeedStitch>>.internal(
      exploreFeed,
      name: r'exploreFeedProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$exploreFeedHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef ExploreFeedRef = AutoDisposeFutureProviderRef<List<FeedStitch>>;
String _$followingFeedHash() => r'ddb43b3b9d53e7263641fe17d2c1f4f535ac3ed9';

/// See also [followingFeed].
@ProviderFor(followingFeed)
final followingFeedProvider =
    AutoDisposeFutureProvider<List<FeedStitch>>.internal(
      followingFeed,
      name: r'followingFeedProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$followingFeedHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef FollowingFeedRef = AutoDisposeFutureProviderRef<List<FeedStitch>>;
String _$feedLaneControllerHash() =>
    r'86568b06c936ad0f40cb6b2e90337334ab53e3ec';

/// See also [FeedLaneController].
@ProviderFor(FeedLaneController)
final feedLaneControllerProvider =
    AutoDisposeNotifierProvider<FeedLaneController, FeedLane>.internal(
      FeedLaneController.new,
      name: r'feedLaneControllerProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$feedLaneControllerHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$FeedLaneController = AutoDisposeNotifier<FeedLane>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
