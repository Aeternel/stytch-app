import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/stytch_colors.dart';
import '../../../core/widgets/edge_button.dart';
import '../../../core/widgets/edge_panel.dart';
import '../../../core/widgets/loading_or_error.dart';
import '../../auth/provider/auth_controller.dart';
import '../../racks/provider/racks_provider.dart';
import '../provider/closet_provider.dart';

@RoutePage()
class ClosetScreen extends ConsumerWidget {
  const ClosetScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(myClosetProvider);
    final racks = ref.watch(myRacksProvider);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 120),
      children: [
        LoadingOrError(
          value: profile,
          data: () {
            final closet = profile.requireValue;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'CLOSET',
                        style: Theme.of(
                          context,
                        ).textTheme.displayMedium?.copyWith(fontSize: 42),
                      ),
                    ),
                    SizedBox(
                      width: 132,
                      child: EdgeButton(
                        label: 'Log Out',
                        accent: StytchColors.gold,
                        isGhost: true,
                        icon: Icons.logout,
                        onPressed: () async {
                          await ref
                              .read(authControllerProvider.notifier)
                              .logout();
                          if (context.mounted) {
                            context.router.replaceAll([const LoginRoute()]);
                          }
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                EdgePanel(
                  accent: StytchColors.gold,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        closet.displayName,
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '@${closet.username}',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: StytchColors.textDim,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        closet.bio,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          _StatTile(
                            label: 'Drops',
                            value: '${closet.totalDrops}',
                            accent: StytchColors.gold,
                          ),
                          _StatTile(
                            label: 'Likes',
                            value: '${closet.totalLikesReceived}',
                            accent: StytchColors.textBright,
                          ),
                          _StatTile(
                            label: 'Saves',
                            value: '${closet.totalSavesReceived}',
                            accent: StytchColors.goldSoft,
                          ),
                          _StatTile(
                            label: 'Followers',
                            value: '${closet.followerCount}',
                            accent: StytchColors.textLight,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'TOP PATCHES',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: closet.topPatches
                      .map(
                        (patch) => Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: StytchColors.panelElevated,
                            border: Border.all(color: StytchColors.borderMid),
                          ),
                          child: Text(
                            patch.name.toUpperCase(),
                            style: Theme.of(context).textTheme.labelMedium
                                ?.copyWith(color: StytchColors.textLight),
                          ),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'RACKS',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    TextButton(
                      onPressed: () => ref.invalidate(myRacksProvider),
                      child: const Text('Refresh'),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                LoadingOrError(
                  value: racks,
                  data: () {
                    final rackItems = racks.requireValue;
                    return Column(
                      children: rackItems
                          .map(
                            (rack) => Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: InkWell(
                                onTap: () => context.router.push(
                                  RackDetailsRoute(rack: rack),
                                ),
                                child: EdgePanel(
                                  accent: StytchColors.borderLight,
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              rack.name,
                                              style: Theme.of(
                                                context,
                                              ).textTheme.titleMedium,
                                            ),
                                            const SizedBox(height: 6),
                                            Text(
                                              rack.description,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodyMedium
                                                  ?.copyWith(
                                                    color: StytchColors.textDim,
                                                  ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Text(
                                        '${rack.stitchCount}',
                                        style: Theme.of(context)
                                            .textTheme
                                            .headlineSmall
                                            ?.copyWith(color: StytchColors.hot),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    );
                  },
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.value,
    required this.accent,
  });

  final String label;
  final String value;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 140,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: StytchColors.panelElevated,
        border: Border.all(color: StytchColors.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(color: accent),
          ),
          Text(
            label.toUpperCase(),
            style: Theme.of(
              context,
            ).textTheme.labelSmall?.copyWith(color: StytchColors.textFaint),
          ),
        ],
      ),
    );
  }
}
