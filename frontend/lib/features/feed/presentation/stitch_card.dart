import 'package:flutter/material.dart';

import '../../../core/theme/stytch_colors.dart';
import '../../../core/widgets/edge_panel.dart';
import '../model/feed_stitch.dart';

class StitchCard extends StatefulWidget {
  const StitchCard({super.key, required this.stitch});

  final FeedStitch stitch;

  @override
  State<StitchCard> createState() => _StitchCardState();
}

class _StitchCardState extends State<StitchCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    )..forward();
    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final stitch = widget.stitch;
    final media = stitch.media.isNotEmpty ? stitch.media.first : null;

    return FadeTransition(
      opacity: _animation,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.08),
          end: Offset.zero,
        ).animate(_animation),
        child: EdgePanel(
          accent: StytchColors.borderLight,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    height: 34,
                    width: 34,
                    decoration: BoxDecoration(
                      border: Border.all(color: StytchColors.borderLight),
                    ),
                    child: const Icon(Icons.person, size: 17),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          stitch.closet.displayName,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        Text(
                          '@${stitch.closet.username}',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: StytchColors.textFaint),
                        ),
                      ],
                    ),
                  ),
                  if (stitch.eventPreview != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: StytchColors.borderLight),
                      ),
                      child: Text(
                        'RUNWAY',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: StytchColors.textBright,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                height: 240,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: StytchColors.black,
                  border: Border.all(color: StytchColors.borderLight),
                  image: media != null && media.url.isNotEmpty
                      ? DecorationImage(
                          image: NetworkImage(media.url),
                          fit: BoxFit.cover,
                        )
                      : null,
                ),
                child: media == null || media.url.isEmpty
                    ? const Center(
                        child: Icon(
                          Icons.camera_alt_outlined,
                          color: StytchColors.textFaint,
                        ),
                      )
                    : null,
              ),
              if (stitch.patches.isNotEmpty) ...[
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: stitch.patches
                      .map(
                        (patch) => Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            border: Border.all(color: StytchColors.borderLight),
                          ),
                          child: Text(
                            patch.name.toUpperCase(),
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(
                                  color: StytchColors.textLight,
                                  letterSpacing: 1.1,
                                ),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ],
              const SizedBox(height: 16),
              Text(
                stitch.caption,
                style: Theme.of(
                  context,
                ).textTheme.bodyLarge?.copyWith(height: 1.45),
              ),
              const SizedBox(height: 18),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  _MetricButton(
                    icon: Icons.favorite_border,
                    value: stitch.likeCount,
                  ),
                  _MetricButton(
                    icon: Icons.chat_bubble_outline,
                    value: stitch.commentCount,
                  ),
                  _MetricButton(
                    icon: Icons.bookmark_border,
                    value: stitch.saveCount,
                  ),
                  _MetricButton(
                    icon: Icons.visibility_outlined,
                    value: stitch.viewCount,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetricButton extends StatelessWidget {
  const _MetricButton({required this.icon, required this.value});

  final IconData icon;
  final int value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(
        border: Border.all(color: StytchColors.borderLight),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: StytchColors.textBright),
          const SizedBox(width: 8),
          Text(
            '$value',
            style: Theme.of(
              context,
            ).textTheme.labelLarge?.copyWith(color: StytchColors.textBright),
          ),
        ],
      ),
    );
  }
}
