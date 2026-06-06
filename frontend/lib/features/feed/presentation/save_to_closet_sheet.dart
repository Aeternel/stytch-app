import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/stytch_colors.dart';
import '../../racks/provider/racks_provider.dart';
import '../../racks/repo/racks_repository.dart';
import '../model/feed_stitch.dart';
import '../provider/feed_stitch_controller.dart';

class SaveToClosetSheet extends ConsumerStatefulWidget {
  const SaveToClosetSheet({super.key, required this.stitch});

  final FeedStitch stitch;

  @override
  ConsumerState<SaveToClosetSheet> createState() => _SaveToClosetSheetState();
}

class _SaveToClosetSheetState extends ConsumerState<SaveToClosetSheet> {
  final _nameController = TextEditingController();
  bool _showCreate = false;
  bool _isPublic = false;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _saveToRack({int? rackId}) async {
    if (_isSubmitting) {
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      await ref
          .read(feedStitchControllerProvider(widget.stitch).notifier)
          .saveToRack(rackId: rackId);
      ref.invalidate(myRacksProvider);
      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } catch (_) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not save this post right now.')),
      );
      setState(() => _isSubmitting = false);
    }
  }

  Future<void> _createAndSave() async {
    final name = _nameController.text.trim();
    if (name.isEmpty || _isSubmitting) {
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final rack = await ref
          .read(racksRepositoryProvider)
          .createRack(name: name, visibility: _isPublic ? 'public' : 'private');
      await ref
          .read(feedStitchControllerProvider(widget.stitch).notifier)
          .saveToRack(rackId: rack.id);
      ref.invalidate(myRacksProvider);
      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } catch (_) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not create that category yet.')),
      );
      setState(() => _isSubmitting = false);
    }
  }

  Future<void> _removeFromSaved() async {
    if (_isSubmitting) {
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      await ref
          .read(feedStitchControllerProvider(widget.stitch).notifier)
          .removeFromSaved();
      ref.invalidate(myRacksProvider);
      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } catch (_) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not remove this post right now.')),
      );
      setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final racks = ref.watch(myRacksProvider);

    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
        decoration: const BoxDecoration(
          color: StytchColors.black,
          border: Border(top: BorderSide(color: StytchColors.borderLight)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Save to closet',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: StytchColors.textBright,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Choose a category or make a fresh one.',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: StytchColors.textDim),
            ),
            const SizedBox(height: 18),
            racks.when(
              data: (items) => Column(
                children: [
                  for (final rack in items)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _RackChoiceTile(
                        rackName: rack.name,
                        isPublic: rack.isPublic,
                        count: rack.stitchCount,
                        imageUrl: rack.coverImageUrl,
                        onTap: () => _saveToRack(rackId: rack.id),
                      ),
                    ),
                ],
              ),
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Center(
                  child: CircularProgressIndicator(color: StytchColors.gold),
                ),
              ),
              error: (_, _) => const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  'Could not load categories.',
                  style: TextStyle(color: StytchColors.red),
                ),
              ),
            ),
            const SizedBox(height: 8),
            InkWell(
              onTap: _isSubmitting
                  ? null
                  : () => setState(() => _showCreate = !_showCreate),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  border: Border.all(color: StytchColors.borderLight),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.add_rounded,
                      color: StytchColors.textBright,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Create a new category',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              color: StytchColors.textBright,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (_showCreate) ...[
              const SizedBox(height: 14),
              TextField(
                controller: _nameController,
                style: const TextStyle(color: StytchColors.textBright),
                decoration: const InputDecoration(
                  labelText: 'Category name',
                  hintText: 'Archive, Summer fits, Try soon...',
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _VisibilityChoice(
                      label: 'Private',
                      selected: !_isPublic,
                      onTap: () => setState(() => _isPublic = false),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _VisibilityChoice(
                      label: 'Public',
                      selected: _isPublic,
                      onTap: () => setState(() => _isPublic = true),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _isSubmitting ? null : _createAndSave,
                  style: FilledButton.styleFrom(
                    backgroundColor: StytchColors.gold,
                    foregroundColor: StytchColors.black,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Text('Create and save'),
                ),
              ),
            ],
            if (widget.stitch.hasSaved) ...[
              const SizedBox(height: 14),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: _isSubmitting ? null : _removeFromSaved,
                  child: const Text('Remove from Saved'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _RackChoiceTile extends StatelessWidget {
  const _RackChoiceTile({
    required this.rackName,
    required this.isPublic,
    required this.count,
    required this.imageUrl,
    required this.onTap,
  });

  final String rackName;
  final bool isPublic;
  final int count;
  final String imageUrl;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          border: Border.all(color: StytchColors.borderLight),
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: StytchColors.panel,
                border: Border.all(color: StytchColors.borderFaint),
                image: imageUrl.isNotEmpty
                    ? DecorationImage(
                        image: NetworkImage(imageUrl),
                        fit: BoxFit.cover,
                      )
                    : null,
              ),
              child: imageUrl.isEmpty
                  ? const Icon(
                      Icons.collections_bookmark_outlined,
                      color: StytchColors.textBright,
                    )
                  : null,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    rackName,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: StytchColors.textBright,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${isPublic ? 'Public' : 'Private'} · $count posts',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: StytchColors.textDim,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.north_east_rounded, color: StytchColors.gold),
          ],
        ),
      ),
    );
  }
}

class _VisibilityChoice extends StatelessWidget {
  const _VisibilityChoice({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: selected
              ? StytchColors.textBright.withValues(alpha: 0.08)
              : Colors.transparent,
          border: Border.all(
            color: selected
                ? StytchColors.textBright
                : StytchColors.borderFaint,
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: StytchColors.textBright,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}
