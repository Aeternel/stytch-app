import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/stytch_colors.dart';
import '../model/feed_stitch.dart';
import '../provider/feed_stitch_controller.dart';
import 'comments_sheet.dart';
import 'save_to_closet_sheet.dart';

class StitchCard extends ConsumerStatefulWidget {
  const StitchCard({
    super.key,
    required this.stitch,
    this.enableNavigation = true,
    this.showBottomBorder = true,
  });

  final FeedStitch stitch;
  final bool enableNavigation;
  final bool showBottomBorder;

  @override
  ConsumerState<StitchCard> createState() => _StitchCardState();
}

class _StitchCardState extends ConsumerState<StitchCard>
    with TickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _animation;
  late final AnimationController _likeBurstController;
  late final Animation<double> _likeBurstScale;
  late final Animation<double> _likeBurstOpacity;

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
    _likeBurstController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );
    _likeBurstScale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 0.7,
          end: 1.16,
        ).chain(CurveTween(curve: Curves.easeOutBack)),
        weight: 65,
      ),
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 1.16,
          end: 0.94,
        ).chain(CurveTween(curve: Curves.easeInOut)),
        weight: 35,
      ),
    ]).animate(_likeBurstController);
    _likeBurstOpacity = TweenSequence<double>([
      TweenSequenceItem(tween: Tween<double>(begin: 0, end: 1), weight: 20),
      TweenSequenceItem(tween: Tween<double>(begin: 1, end: 1), weight: 35),
      TweenSequenceItem(tween: Tween<double>(begin: 1, end: 0), weight: 45),
    ]).animate(_likeBurstController);
  }

  @override
  void dispose() {
    _controller.dispose();
    _likeBurstController.dispose();
    super.dispose();
  }

  Future<void> _handleDoubleTap(FeedStitchState state) async {
    _likeBurstController.forward(from: 0);
    if (!state.stitch.hasLiked) {
      await _runAction(() async {
        await ref
            .read(feedStitchControllerProvider(widget.stitch).notifier)
            .ensureLiked();
      });
    }
  }

  Future<void> _handleLikeTap() async {
    await _runAction(() async {
      final liked = await ref
          .read(feedStitchControllerProvider(widget.stitch).notifier)
          .toggleLike();
      if (liked) {
        _likeBurstController.forward(from: 0);
      }
    });
  }

  Future<void> _handleSaveTap() async {
    await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => SaveToClosetSheet(stitch: widget.stitch),
    );
  }

  Future<void> _handleCommentTap() async {
    await showCommentsSheet(context, widget.stitch);
  }

  void _openDetail() {
    if (!widget.enableNavigation) {
      return;
    }

    context.router.push(
      StitchDetailRoute(
        stitchId: widget.stitch.id,
        initialStitch: widget.stitch,
      ),
    );
  }

  Future<void> _runAction(Future<void> Function() action) async {
    try {
      await action();
    } catch (_) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not update that action right now.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(feedStitchControllerProvider(widget.stitch));
    final stitch = state.stitch;
    final media = stitch.media.isNotEmpty ? stitch.media.first : null;
    final mediaAspectRatio =
        media != null && media.width > 0 && media.height > 0
        ? media.width / media.height
        : 4 / 5;

    return FadeTransition(
      opacity: _animation,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.08),
          end: Offset.zero,
        ).animate(_animation),
        child: Container(
          padding: const EdgeInsets.only(bottom: 18),
          decoration: BoxDecoration(
            border: widget.showBottomBorder
                ? const Border(
                    bottom: BorderSide(
                      color: StytchColors.borderDark,
                      width: 1,
                    ),
                  )
                : null,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    height: 38,
                    width: 38,
                    decoration: const BoxDecoration(
                      color: StytchColors.panel,
                      shape: BoxShape.circle,
                      border: Border.fromBorderSide(
                        BorderSide(color: StytchColors.borderLight),
                      ),
                    ),
                    child: const Icon(Icons.person, size: 18),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          stitch.closet.displayName,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(color: StytchColors.textBright),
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
                    Text(
                      'Runway',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: StytchColors.gold,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              GestureDetector(
                onTap: _openDetail,
                onDoubleTap: () => _handleDoubleTap(state),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    AspectRatio(
                      aspectRatio: mediaAspectRatio,
                      child: Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: StytchColors.black,
                          border: Border.all(color: StytchColors.borderFaint),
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
                    ),
                    IgnorePointer(
                      child: AnimatedBuilder(
                        animation: _likeBurstController,
                        builder: (context, child) {
                          return Opacity(
                            opacity: _likeBurstOpacity.value,
                            child: Transform.scale(
                              scale: _likeBurstScale.value,
                              child: child,
                            ),
                          );
                        },
                        child: Container(
                          height: 88,
                          width: 88,
                          decoration: BoxDecoration(
                            color: StytchColors.black.withValues(alpha: 0.28),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: StytchColors.textBright.withValues(
                                alpha: 0.45,
                              ),
                            ),
                          ),
                          child: const Icon(
                            Icons.favorite,
                            color: StytchColors.textBright,
                            size: 42,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  _MetricButton(
                    icon: stitch.hasLiked
                        ? Icons.favorite
                        : Icons.favorite_border,
                    value: stitch.likeCount,
                    active: stitch.hasLiked,
                    pending: state.isLikePending,
                    onTap: _handleLikeTap,
                  ),
                  const SizedBox(width: 16),
                  _MetricButton(
                    icon: Icons.chat_bubble_outline,
                    value: stitch.commentCount,
                    onTap: _handleCommentTap,
                  ),
                  const SizedBox(width: 16),
                  _MetricButton(
                    value: stitch.saveCount,
                    active: stitch.hasSaved,
                    pending: state.isSavePending,
                    onTap: _handleSaveTap,
                    customIcon: _RackSaveIcon(active: stitch.hasSaved),
                  ),
                  const SizedBox(width: 16),
                  _MetricButton(
                    icon: Icons.share_outlined,
                    value: stitch.shareCount,
                  ),
                  const Spacer(),
                  Text(
                    '${stitch.viewCount} views',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: StytchColors.textFaint,
                    ),
                  ),
                ],
              ),
              if (stitch.patches.isNotEmpty) ...[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: stitch.patches
                      .take(3)
                      .map(
                        (patch) => Text(
                          '#${patch.name}',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: StytchColors.textDim,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      )
                      .toList(),
                ),
              ],
              const SizedBox(height: 10),
              RichText(
                text: TextSpan(
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: StytchColors.textLight,
                    height: 1.45,
                  ),
                  children: [
                    TextSpan(
                      text: '${stitch.closet.username} ',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: StytchColors.textBright,
                      ),
                    ),
                    TextSpan(text: stitch.caption),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetricButton extends StatelessWidget {
  const _MetricButton({
    this.icon,
    required this.value,
    this.active = false,
    this.pending = false,
    this.onTap,
    this.customIcon,
  });

  final IconData? icon;
  final int value;
  final bool active;
  final bool pending;
  final VoidCallback? onTap;
  final Widget? customIcon;

  @override
  Widget build(BuildContext context) {
    final color = active ? StytchColors.gold : StytchColors.textBright;
    final content = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (customIcon != null)
            customIcon!
          else
            Icon(icon, size: 24, color: color),
          const SizedBox(width: 8),
          Text(
            '$value',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(color: color),
          ),
        ],
      ),
    );

    if (onTap == null) {
      return content;
    }

    return InkWell(
      onTap: pending ? null : onTap,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 160),
        opacity: pending ? 0.45 : 1,
        child: content,
      ),
    );
  }
}

class _RackSaveIcon extends StatelessWidget {
  const _RackSaveIcon({required this.active});

  final bool active;

  @override
  Widget build(BuildContext context) {
    final color = active ? StytchColors.gold : StytchColors.textBright;
    return SizedBox(
      width: 24,
      height: 24,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 6,
            top: 3,
            child: Container(
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                border: Border.all(color: color.withValues(alpha: 0.45)),
              ),
            ),
          ),
          Positioned(
            left: 2,
            top: 8,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                color: active ? color : Colors.transparent,
                border: Border.all(color: color),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
