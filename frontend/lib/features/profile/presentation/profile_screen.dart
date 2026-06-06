import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/stytch_colors.dart';
import '../../../core/widgets/edge_button.dart';
import '../../../core/widgets/stitch_grid_tile.dart';
import '../../auth/provider/auth_controller.dart';
import '../../closet/provider/closet_provider.dart';
import '../../feed/model/feed_stitch.dart';
import '../../racks/model/rack_collection.dart';
import '../../racks/provider/racks_provider.dart';

enum _ProfileSurface { posts, collections }

@RoutePage()
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  _ProfileSurface _surface = _ProfileSurface.posts;

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(myClosetProvider);
    final posts = ref.watch(myClosetPostsProvider);
    final racks = ref.watch(myRacksProvider);

    if (profile.isLoading || posts.isLoading || racks.isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: StytchColors.gold),
      );
    }

    if (profile.hasError || posts.hasError || racks.hasError) {
      final error = profile.error ?? posts.error ?? racks.error;
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            '$error',
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: StytchColors.red),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    final closet = profile.requireValue;
    final items = posts.requireValue;
    final publicRacks = racks.requireValue
        .where((rack) => rack.isPublic)
        .toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 112),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                closet.username,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: StytchColors.textBright,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            IconButton(
              onPressed: () {
                ref.invalidate(myClosetPostsProvider);
                ref.invalidate(myRacksProvider);
              },
              icon: const Icon(Icons.refresh_rounded),
            ),
            IconButton(
              onPressed: () async {
                await ref.read(authControllerProvider.notifier).logout();
                if (context.mounted) {
                  context.router.replaceAll([const LoginRoute()]);
                }
              },
              icon: const Icon(Icons.logout_rounded),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _ProfileAvatar(
              imageUrl: closet.avatarUrl,
              fallbackLabel: closet.displayName,
            ),
            const SizedBox(width: 22),
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _ProfileStat(label: 'posts', value: '${items.length}'),
                  _ProfileStat(
                    label: 'followers',
                    value: '${closet.followerCount}',
                  ),
                  _ProfileStat(
                    label: 'following',
                    value: '${closet.followingCount}',
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Text(
          closet.displayName,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: StytchColors.textBright,
            fontWeight: FontWeight.w700,
          ),
        ),
        if (closet.pronouns.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            closet.pronouns,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: StytchColors.textDim),
          ),
        ],
        if (closet.bio.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(
            closet.bio,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(height: 1.45),
          ),
        ],
        if (closet.locationLabel.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(
            closet.locationLabel,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: StytchColors.textDim),
          ),
        ],
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _ProfileActionButton(
                label: 'Views ${_shortNumber(closet.totalViewsReceived)}',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _ProfileActionButton(
                label: 'Saves ${_shortNumber(closet.totalSavesReceived)}',
              ),
            ),
          ],
        ),
        if (closet.topPatches.isNotEmpty) ...[
          const SizedBox(height: 24),
          SizedBox(
            height: 96,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemBuilder: (context, index) {
                final patch = closet.topPatches[index];
                return _PatchHighlight(label: patch.name);
              },
              separatorBuilder: (context, index) => const SizedBox(width: 14),
              itemCount: closet.topPatches.length,
            ),
          ),
        ],
        const SizedBox(height: 18),
        _GridHeader(
          surface: _surface,
          onSurfaceChanged: (surface) => setState(() => _surface = surface),
        ),
        const SizedBox(height: 12),
        if (_surface == _ProfileSurface.posts)
          _PostsGrid(items: items)
        else
          _CollectionsGrid(racks: publicRacks),
      ],
    );
  }
}

class _ProfileAvatar extends StatelessWidget {
  const _ProfileAvatar({required this.imageUrl, required this.fallbackLabel});

  final String imageUrl;
  final String fallbackLabel;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 92,
      height: 92,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: StytchColors.borderLight, width: 1.4),
        image: imageUrl.isNotEmpty
            ? DecorationImage(image: NetworkImage(imageUrl), fit: BoxFit.cover)
            : null,
      ),
      child: imageUrl.isEmpty
          ? Center(
              child: Text(
                fallbackLabel.isNotEmpty ? fallbackLabel[0].toUpperCase() : 'C',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            )
          : null,
    );
  }
}

class _ProfileStat extends StatelessWidget {
  const _ProfileStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: StytchColors.textBright,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: StytchColors.textDim),
        ),
      ],
    );
  }
}

class _ProfileActionButton extends StatelessWidget {
  const _ProfileActionButton({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return EdgeButton(
      label: label,
      accent: StytchColors.textBright,
      isGhost: true,
      onPressed: () {},
    );
  }
}

class _PatchHighlight extends StatelessWidget {
  const _PatchHighlight({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 74,
      child: Column(
        children: [
          Container(
            width: 68,
            height: 68,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: StytchColors.borderLight),
            ),
            child: Center(
              child: Text(
                label.isNotEmpty ? label[0].toUpperCase() : '',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: StytchColors.textDim),
          ),
        ],
      ),
    );
  }
}

class _GridHeader extends StatelessWidget {
  const _GridHeader({required this.surface, required this.onSurfaceChanged});

  final _ProfileSurface surface;
  final ValueChanged<_ProfileSurface> onSurfaceChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _GridTab(
            icon: Icons.grid_on_rounded,
            selected: surface == _ProfileSurface.posts,
            onTap: () => onSurfaceChanged(_ProfileSurface.posts),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _GridTab(
            icon: Icons.collections_bookmark_outlined,
            selected: surface == _ProfileSurface.collections,
            onTap: () => onSurfaceChanged(_ProfileSurface.collections),
          ),
        ),
      ],
    );
  }
}

class _GridTab extends StatelessWidget {
  const _GridTab({
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: selected
                  ? StytchColors.textBright
                  : StytchColors.borderFaint,
              width: 1.5,
            ),
          ),
        ),
        child: Icon(
          icon,
          color: selected ? StytchColors.textBright : StytchColors.textFaint,
          size: 24,
        ),
      ),
    );
  }
}

class _PostsGrid extends StatelessWidget {
  const _PostsGrid({required this.items});

  final List<FeedStitch> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 40),
        child: Text(
          'No posts yet.',
          textAlign: TextAlign.center,
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: StytchColors.textDim),
        ),
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 2,
        mainAxisSpacing: 2,
      ),
      itemBuilder: (context, index) {
        final stitch = items[index];
        final media = stitch.media.isNotEmpty ? stitch.media.first : null;
        return StitchGridTile(
          imageUrl: media?.thumbnailUrl.isNotEmpty == true
              ? media!.thumbnailUrl
              : media?.url ?? '',
          viewCount: stitch.viewCount,
          onTap: () => context.router.push(
            StitchDetailRoute(stitchId: stitch.id, initialStitch: stitch),
          ),
        );
      },
    );
  }
}

class _CollectionsGrid extends StatelessWidget {
  const _CollectionsGrid({required this.racks});

  final List<RackCollection> racks;

  @override
  Widget build(BuildContext context) {
    if (racks.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 40),
        child: Text(
          'No public collections yet.',
          textAlign: TextAlign.center,
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: StytchColors.textDim),
        ),
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: racks.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 0.86,
      ),
      itemBuilder: (context, index) {
        final rack = racks[index];
        return _CollectionTile(rack: rack);
      },
    );
  }
}

class _CollectionTile extends StatelessWidget {
  const _CollectionTile({required this.rack});

  final RackCollection rack;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => context.router.push(RackDetailsRoute(rack: rack)),
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: StytchColors.borderFaint),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: StytchColors.panel,
                  image: rack.coverImageUrl.isNotEmpty
                      ? DecorationImage(
                          image: NetworkImage(rack.coverImageUrl),
                          fit: BoxFit.cover,
                        )
                      : null,
                ),
                child: rack.coverImageUrl.isEmpty
                    ? const Center(
                        child: Icon(
                          Icons.collections_bookmark_outlined,
                          color: StytchColors.textBright,
                          size: 30,
                        ),
                      )
                    : null,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 10, 10, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    rack.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: StytchColors.textBright,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${rack.stitchCount} saved posts',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: StytchColors.textDim,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _shortNumber(int value) {
  if (value >= 1000000) {
    return '${(value / 1000000).toStringAsFixed(1)}M';
  }
  if (value >= 1000) {
    return '${(value / 1000).toStringAsFixed(1)}K';
  }
  return '$value';
}
