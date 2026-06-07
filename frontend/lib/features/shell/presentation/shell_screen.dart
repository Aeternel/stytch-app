import 'dart:ui';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/stytch_colors.dart';
import '../../../core/widgets/edge_scaffold.dart';
import '../../search/presentation/search_screen.dart';

@RoutePage()
class ShellScreen extends StatefulWidget {
  const ShellScreen({super.key});

  @override
  State<ShellScreen> createState() => _ShellScreenState();
}

class _ShellScreenState extends State<ShellScreen> {
  bool _searchOpen = false;

  @override
  Widget build(BuildContext context) {
    return AutoTabsRouter(
      routes: const [
        FeedRoute(),
        ComposeRoute(),
        EventsRoute(),
        NotificationsRoute(),
        ClosetRoute(),
        ProfileRoute(),
      ],
      builder: (context, child) {
        final tabsRouter = AutoTabsRouter.of(context);
        final navItems = [
          (index: 0, icon: Icons.home_filled, label: 'Home'),
          (index: 4, icon: Icons.checkroom_outlined, label: 'Closet'),
          (index: 5, icon: Icons.account_circle_outlined, label: 'Profile'),
        ];

        return EdgeScaffold(
          child: Stack(
            children: [
              Positioned.fill(key: const ValueKey('shell-content'), child: child),
              if (_searchOpen)
                Positioned.fill(
                  key: const ValueKey('shell-search-overlay'),
                  child: const SearchScreen(),
                ),
              Positioned(
                key: const ValueKey('shell-navbar'),
                left: 12,
                right: 12,
                bottom: 10,
                child: ClipRRect(
                  borderRadius: BorderRadius.zero,
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                    child: Container(
                      height: 58,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      decoration: BoxDecoration(
                        color: StytchColors.black.withValues(alpha: 0.72),
                        border: Border.all(
                          color: StytchColors.textBright.withValues(
                            alpha: 0.14,
                          ),
                        ),
                        borderRadius: BorderRadius.zero,
                      ),
                      child: Builder(
                        builder: (context) {
                          const searchKey = -1;
                          final entries = [
                            navItems[0],
                            (
                              index: searchKey,
                              icon: Icons.search_rounded,
                              label: 'Search',
                            ),
                            navItems[1],
                            navItems[2],
                          ];

                          return Row(
                            children: [
                              for (final entry in entries)
                                Expanded(
                                  child: _ShellNavItem(
                                    icon: entry.icon,
                                    label: entry.label,
                                    selected: entry.index == searchKey
                                        ? _searchOpen
                                        : (!_searchOpen &&
                                              tabsRouter.activeIndex ==
                                                  entry.index),
                                    onTap: () {
                                      if (entry.index == searchKey) {
                                        setState(
                                          () => _searchOpen = !_searchOpen,
                                        );
                                      } else {
                                        setState(() => _searchOpen = false);
                                        tabsRouter.setActiveIndex(entry.index);
                                      }
                                    },
                                  ),
                                ),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ShellNavItem extends StatelessWidget {
  const _ShellNavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: AnimatedSlide(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        offset: Offset(0, selected ? -0.05 : 0),
        child: AnimatedScale(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          scale: selected ? 1.06 : 1,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 22,
                color: selected
                    ? StytchColors.textBright
                    : StytchColors.textFaint,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: selected
                      ? StytchColors.textBright
                      : StytchColors.textFaint,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                width: selected ? 14 : 4,
                height: 2,
                decoration: BoxDecoration(
                  color: selected
                      ? StytchColors.textBright
                      : Colors.transparent,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
