import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/stytch_colors.dart';
import '../../closet/provider/closet_provider.dart';
import '../model/feed_stitch.dart';

class _MockComment {
  _MockComment({
    required this.authorName,
    required this.authorHandle,
    required this.message,
    required this.timeLabel,
    required this.likeCount,
    this.avatarUrl = '',
    this.isMine = false,
  });

  final String authorName;
  final String authorHandle;
  final String message;
  final String timeLabel;
  final int likeCount;
  final String avatarUrl;
  final bool isMine;
}

final List<_MockComment> _seedComments = [
  _MockComment(
    authorName: 'ridingrhyme',
    authorHandle: 'ridingrhyme',
    message: 'Thank you for these!',
    timeLabel: '1d',
    likeCount: 78,
  ),
  _MockComment(
    authorName: 'wardrobewhisper',
    authorHandle: 'wardrobewhisper',
    message:
        "damn i didn't even realize i already did all this except for the "
        "cleaning one, lemme go clean.",
    timeLabel: '1d',
    likeCount: 46,
  ),
  _MockComment(
    authorName: 'lightcow69',
    authorHandle: 'lightcow69',
    message: 'Absolutely amazing',
    timeLabel: '1d',
    likeCount: 32,
  ),
  _MockComment(
    authorName: 'kriseliassen',
    authorHandle: 'kriseliassen',
    message: 'Thank you!',
    timeLabel: '1d',
    likeCount: 19,
  ),
];

Future<void> showCommentsSheet(BuildContext context, FeedStitch stitch) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => CommentsSheet(stitch: stitch),
  );
}

class CommentsSheet extends ConsumerStatefulWidget {
  const CommentsSheet({super.key, required this.stitch});

  final FeedStitch stitch;

  @override
  ConsumerState<CommentsSheet> createState() => _CommentsSheetState();
}

class _CommentsSheetState extends ConsumerState<CommentsSheet> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  late final List<_MockComment> _comments;

  @override
  void initState() {
    super.initState();
    _comments = List.of(_seedComments);
    _controller.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _send(String displayName, String username, String avatarUrl) {
    final text = _controller.text.trim();
    if (text.isEmpty) {
      return;
    }
    setState(() {
      _comments.insert(
        0,
        _MockComment(
          authorName: displayName.isNotEmpty ? displayName : username,
          authorHandle: username,
          message: text,
          timeLabel: 'now',
          likeCount: 0,
          avatarUrl: avatarUrl,
          isMine: true,
        ),
      );
      _controller.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final closet = ref.watch(myClosetProvider);
    final me = closet.asData?.value;
    final viewInsets = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: viewInsets),
      child: FractionallySizedBox(
        heightFactor: 0.82,
        child: Container(
          decoration: const BoxDecoration(
            color: StytchColors.black,
            border: Border(top: BorderSide(color: StytchColors.borderLight)),
          ),
          child: Column(
            children: [
              const SizedBox(height: 10),
              Container(
                width: 36,
                height: 4,
                color: StytchColors.borderFaint,
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  const SizedBox(width: 48),
                  Expanded(
                    child: Text(
                      '${_comments.length} comments',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: StytchColors.textBright,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 48,
                    child: IconButton(
                      onPressed: () => Navigator.of(context).maybePop(),
                      icon: const Icon(Icons.close_rounded),
                      color: StytchColors.textFaint,
                    ),
                  ),
                ],
              ),
              const Divider(height: 1, color: StytchColors.borderDark),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
                  itemCount: _comments.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 18),
                  itemBuilder: (context, index) =>
                      _CommentTile(comment: _comments[index]),
                ),
              ),
              const Divider(height: 1, color: StytchColors.borderDark),
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      _Avatar(
                        avatarUrl: me?.avatarUrl ?? '',
                        fallbackLabel: me?.displayName ?? '',
                        size: 36,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: _controller,
                          focusNode: _focusNode,
                          minLines: 1,
                          maxLines: 4,
                          textCapitalization: TextCapitalization.sentences,
                          style: const TextStyle(
                            color: StytchColors.textBright,
                          ),
                          decoration: const InputDecoration(
                            hintText: 'Add comment...',
                            isDense: true,
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      _SendButton(
                        enabled: _controller.text.trim().isNotEmpty,
                        onTap: () => _send(
                          me?.displayName ?? '',
                          me?.username ?? 'you',
                          me?.avatarUrl ?? '',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SendButton extends StatelessWidget {
  const _SendButton({required this.enabled, required this.onTap});

  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: enabled ? onTap : null,
      child: Container(
        width: 44,
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: enabled ? StytchColors.gold : StytchColors.panelElevated,
          border: Border.all(
            color: enabled ? StytchColors.gold : StytchColors.borderFaint,
          ),
        ),
        child: Icon(
          Icons.arrow_upward_rounded,
          size: 20,
          color: enabled ? StytchColors.black : StytchColors.textFaint,
        ),
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({
    required this.avatarUrl,
    required this.fallbackLabel,
    required this.size,
  });

  final String avatarUrl;
  final String fallbackLabel;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: StytchColors.panel,
        border: Border.all(color: StytchColors.borderLight),
        image: avatarUrl.isNotEmpty
            ? DecorationImage(image: NetworkImage(avatarUrl), fit: BoxFit.cover)
            : null,
      ),
      child: avatarUrl.isEmpty
          ? Center(
              child: Text(
                fallbackLabel.isNotEmpty ? fallbackLabel[0].toUpperCase() : '?',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: StytchColors.textBright,
                  fontWeight: FontWeight.w700,
                ),
              ),
            )
          : null,
    );
  }
}

class _CommentTile extends StatelessWidget {
  const _CommentTile({required this.comment});

  final _MockComment comment;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Avatar(
          avatarUrl: comment.avatarUrl,
          fallbackLabel: comment.authorName,
          size: 36,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                comment.authorHandle,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: StytchColors.textFaint,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                comment.message,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: StytchColors.textLight,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Text(
                    comment.timeLabel,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: StytchColors.textFaint,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Text(
                    'Reply',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: StytchColors.textFaint,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (comment.isMine) ...[
                    const SizedBox(width: 14),
                    Text(
                      'You',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: StytchColors.gold,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Column(
          children: [
            const Icon(
              Icons.favorite_border,
              size: 18,
              color: StytchColors.textFaint,
            ),
            const SizedBox(height: 4),
            Text(
              '${comment.likeCount}',
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: StytchColors.textFaint),
            ),
          ],
        ),
      ],
    );
  }
}
