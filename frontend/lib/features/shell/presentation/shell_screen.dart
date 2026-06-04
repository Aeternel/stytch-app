import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/stytch_colors.dart';
import '../../../core/widgets/edge_scaffold.dart';
import '../../../core/widgets/glitch_wordmark.dart';

@RoutePage()
class ShellScreen extends StatelessWidget {
  const ShellScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AutoTabsRouter(
      routes: const [
        FeedRoute(),
        ComposeRoute(),
        EventsRoute(),
        NotificationsRoute(),
        ClosetRoute(),
      ],
      builder: (context, child) {
        final tabsRouter = AutoTabsRouter.of(context);
        final accents = [
          StytchAccents.thread,
          StytchColors.gold,
          StytchAccents.runways,
          StytchAccents.alerts,
          StytchAccents.closet,
        ];
        final labels = ['Thread', 'Drop', 'Runways', 'Alerts', 'Closet'];
        final navItems = [
          (index: 0, label: 'Thread', icon: Icons.grid_view_rounded),
          (index: 2, label: 'Runways', icon: Icons.emoji_events_outlined),
          (
            index: 3,
            label: 'Alerts',
            icon: Icons.notifications_active_outlined,
          ),
          (index: 4, label: 'Closet', icon: Icons.account_box_outlined),
        ];

        return EdgeScaffold(
          child: Stack(
            children: [
              Positioned.fill(child: child),
              Positioned(
                top: 10,
                left: 20,
                right: 20,
                child: Row(
                  children: [
                    const GlitchWordmark(
                      size: 26,
                      accent: StytchColors.textBright,
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: accents[tabsRouter.activeIndex],
                        ),
                        color: StytchColors.black.withValues(alpha: 0.82),
                      ),
                      child: Text(
                        labels[tabsRouter.activeIndex].toUpperCase(),
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: accents[tabsRouter.activeIndex],
                          letterSpacing: 1.2,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                left: 12,
                right: 12,
                bottom: 16,
                child: SizedBox(
                  height: 88,
                  child: Stack(
                    alignment: Alignment.topCenter,
                    clipBehavior: Clip.none,
                    children: [
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        child: Container(
                          height: 68,
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          decoration: BoxDecoration(
                            color: StytchColors.black.withValues(alpha: 0.94),
                            border: Border.all(color: StytchColors.borderLight),
                          ),
                          child: Row(
                            children: [
                              for (final item in navItems.take(2))
                                Expanded(
                                  child: _ShellNavItem(
                                    icon: item.icon,
                                    selected:
                                        tabsRouter.activeIndex == item.index,
                                    accent: accents[item.index],
                                    compactLabel: item.label.substring(0, 1),
                                    onTap: () =>
                                        tabsRouter.setActiveIndex(item.index),
                                  ),
                                ),
                              const SizedBox(width: 80),
                              for (final item in navItems.skip(2))
                                Expanded(
                                  child: _ShellNavItem(
                                    icon: item.icon,
                                    selected:
                                        tabsRouter.activeIndex == item.index,
                                    accent: accents[item.index],
                                    compactLabel: item.label.substring(0, 1),
                                    onTap: () =>
                                        tabsRouter.setActiveIndex(item.index),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                      Positioned(
                        top: 0,
                        child: _ComposeDockButton(
                          selected: tabsRouter.activeIndex == 1,
                          onTap: () => tabsRouter.setActiveIndex(1),
                        ),
                      ),
                    ],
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
    required this.selected,
    required this.accent,
    required this.compactLabel,
    required this.onTap,
  });

  final IconData icon;
  final bool selected;
  final Color accent;
  final String compactLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        decoration: BoxDecoration(
          color: selected ? accent.withValues(alpha: 0.12) : Colors.transparent,
          border: Border.all(color: selected ? accent : Colors.transparent),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 17,
              color: selected ? accent : StytchColors.textFaint,
            ),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                compactLabel,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: selected ? accent : StytchColors.textFaint,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ComposeDockButton extends StatelessWidget {
  const _ComposeDockButton({required this.selected, required this.onTap});

  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        transform: Matrix4.translationValues(0, selected ? 2 : 0, 0),
        child: ClipPath(
          clipper: _DockButtonClipper(),
          child: Container(
            height: 68,
            width: 76,
            decoration: BoxDecoration(
              color: StytchColors.gold,
              border: Border.all(color: StytchColors.black, width: 1.6),
            ),
            child: const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.add, color: StytchColors.black, size: 24),
                SizedBox(height: 2),
                Text(
                  '+',
                  style: TextStyle(
                    color: StytchColors.black,
                    fontFamily: 'InstrumentSans',
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DockButtonClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    const cut = 14.0;
    return Path()
      ..moveTo(cut, 0)
      ..lineTo(size.width - cut, 0)
      ..lineTo(size.width, cut)
      ..lineTo(size.width, size.height - cut)
      ..lineTo(size.width - cut, size.height)
      ..lineTo(cut, size.height)
      ..lineTo(0, size.height - cut)
      ..lineTo(0, cut)
      ..close();
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
