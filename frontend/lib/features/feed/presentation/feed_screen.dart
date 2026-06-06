import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/stytch_colors.dart';
import '../../../core/widgets/loading_or_error.dart';
import '../provider/feed_providers.dart';
import 'stitch_card.dart';

@RoutePage()
class FeedScreen extends ConsumerWidget {
  const FeedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lane = ref.watch(feedLaneControllerProvider);
    final feed = lane == FeedLane.explore
        ? ref.watch(exploreFeedProvider)
        : ref.watch(followingFeedProvider);

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(exploreFeedProvider);
        ref.invalidate(followingFeedProvider);
      },
      color: StytchColors.textBright,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 28, 20, 112),
        children: [
          _HomeHeader(
            lane: lane,
            onAlertsTap: () => AutoTabsRouter.of(context).setActiveIndex(3),
            onCreateTap: () => AutoTabsRouter.of(context).setActiveIndex(1),
            onSearchTap: () => context.router.push(const SearchRoute()),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              _LaneButton(
                label: 'Explore',
                selected: lane == FeedLane.explore,
                onTap: () => ref
                    .read(feedLaneControllerProvider.notifier)
                    .setLane(FeedLane.explore),
              ),
              const SizedBox(width: 10),
              _LaneButton(
                label: 'Following',
                selected: lane == FeedLane.following,
                onTap: () => ref
                    .read(feedLaneControllerProvider.notifier)
                    .setLane(FeedLane.following),
              ),
            ],
          ),
          const SizedBox(height: 22),
          LoadingOrError(
            value: feed,
            data: () {
              final items = feed.requireValue;
              return Column(
                children: [
                  for (final item in items) ...[
                    StitchCard(stitch: item),
                    const SizedBox(height: 16),
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader({
    required this.lane,
    required this.onAlertsTap,
    required this.onCreateTap,
    required this.onSearchTap,
  });

  final FeedLane lane;
  final VoidCallback onAlertsTap;
  final VoidCallback onCreateTap;
  final VoidCallback onSearchTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            SizedBox(
              width: 40,
              height: 40,
              child: IconButton(
                onPressed: onAlertsTap,
                style: IconButton.styleFrom(
                  foregroundColor: StytchColors.textBright,
                ),
                icon: const Icon(Icons.notifications_none_rounded, size: 24),
              ),
            ),
            Expanded(
              child: Text(
                'STYTCH',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: StytchColors.textBright,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.4,
                ),
              ),
            ),
            SizedBox(
              width: 40,
              height: 40,
              child: IconButton(
                onPressed: onCreateTap,
                style: IconButton.styleFrom(
                  foregroundColor: StytchColors.textBright,
                ),
                icon: const Icon(Icons.add_rounded, size: 26),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Text(
          lane == FeedLane.explore ? 'Explore' : 'Following',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            color: StytchColors.textBright,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          lane == FeedLane.explore
              ? 'Discover what people are posting right now.'
              : 'A quieter view of people you follow.',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: StytchColors.textDim,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 16),
        InkWell(
          onTap: onSearchTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(
              color: StytchColors.black.withValues(alpha: 0.36),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: StytchColors.borderFaint),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.search_rounded,
                  color: StytchColors.textDim,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Text(
                  'Search users and closets',
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: StytchColors.textDim),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _LaneButton extends StatelessWidget {
  const _LaneButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: BoxDecoration(
            color: selected ? StytchColors.textBright : Colors.transparent,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected
                  ? StytchColors.textBright
                  : StytchColors.borderFaint,
            ),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: selected ? StytchColors.black : StytchColors.textLight,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}
