import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
      color: StytchColors.gold,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 120),
        children: [
          _ThreadHeader(lane: lane),
          const SizedBox(height: 20),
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
          const SizedBox(height: 18),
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

class _ThreadHeader extends StatelessWidget {
  const _ThreadHeader({required this.lane});

  final FeedLane lane;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Thread',
          style: Theme.of(
            context,
          ).textTheme.displayMedium?.copyWith(fontSize: 42),
        ),
        const SizedBox(height: 10),
        Text(
          lane == FeedLane.explore
              ? 'New frames from the wider grid.'
              : 'Only people you already follow.',
          style: Theme.of(
            context,
          ).textTheme.bodyLarge?.copyWith(color: StytchColors.textDim),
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
            color: selected ? StytchColors.gold : StytchColors.panel,
            border: Border.all(
              color: selected ? StytchColors.gold : StytchColors.borderLight,
            ),
          ),
          child: Text(
            label.toUpperCase(),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: selected ? StytchColors.black : StytchColors.textDim,
            ),
          ),
        ),
      ),
    );
  }
}
