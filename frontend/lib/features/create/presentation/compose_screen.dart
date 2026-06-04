import 'dart:io';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/theme/stytch_colors.dart';
import '../../../core/widgets/edge_button.dart';
import '../../../core/widgets/edge_panel.dart';
import '../provider/create_provider.dart';

@RoutePage()
class ComposeScreen extends ConsumerWidget {
  const ComposeScreen({super.key});

  static const _patches = [
    'Clean Fit',
    'Campus Heat',
    'Oversized Era',
    'Monsoon Mode',
    'All Black',
    'Date Night',
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(composeControllerProvider);
    final controller = ref.read(composeControllerProvider.notifier);
    final picker = ImagePicker();

    ref.listen(composeControllerProvider, (previous, next) {
      final message = next.successMessage ?? next.errorMessage;
      if (message != null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(message)));
      }
    });

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 120),
      children: [
        _ComposeHeader(count: state.selectedImagePaths.length),
        const SizedBox(height: 20),
        EdgePanel(
          accent: StytchColors.borderLight,
          padding: const EdgeInsets.all(0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SectionHeader(
                title: 'Frames',
                trailing: state.selectedImagePaths.isEmpty
                    ? 'Up to 4'
                    : '${state.selectedImagePaths.length}/4',
              ),
              _MediaPickerPanel(
                imagePaths: state.selectedImagePaths,
                onAddTap: () async {
                  final images = await picker.pickMultiImage(imageQuality: 92);
                  if (images.isNotEmpty) {
                    controller.addImages(
                      images.map((image) => image.path).toList(),
                    );
                  }
                },
                onRemoveTap: controller.removeImage,
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 0),
                child: TextFormField(
                  initialValue: state.caption,
                  minLines: 6,
                  maxLines: 9,
                  decoration: const InputDecoration(
                    labelText: 'Caption',
                    hintText: 'What does this fit feel like tonight?',
                  ),
                  onChanged: controller.setCaption,
                ),
              ),
              const Padding(
                padding: EdgeInsets.fromLTRB(18, 18, 18, 0),
                child: _SectionHeader(title: 'Visibility'),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 10, 18, 0),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _ChoiceChip(
                      label: 'Public',
                      selected: state.visibility == 'public',
                      onTap: () => controller.setVisibility('public'),
                    ),
                    _ChoiceChip(
                      label: 'Followers',
                      selected: state.visibility == 'followers_only',
                      onTap: () => controller.setVisibility('followers_only'),
                    ),
                    _ChoiceChip(
                      label: 'Private',
                      selected: state.visibility == 'private',
                      onTap: () => controller.setVisibility('private'),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 0),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    border: Border.all(color: StytchColors.borderLight),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Daily Drop',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Keep one official OOTD signal for streaks.',
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: StytchColors.textDim),
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: state.isDailyDrop,
                        activeThumbColor: StytchColors.gold,
                        activeTrackColor: StytchColors.gold.withValues(
                          alpha: 0.32,
                        ),
                        onChanged: controller.setDailyDrop,
                      ),
                    ],
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.fromLTRB(18, 18, 18, 0),
                child: _SectionHeader(title: 'Patches'),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 10, 18, 0),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _patches
                      .map(
                        (patch) => _ChoiceChip(
                          label: patch,
                          selected: state.selectedPatches.contains(patch),
                          onTap: () => controller.togglePatch(patch),
                        ),
                      )
                      .toList(),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(18),
                child: EdgeButton(
                  label: 'Publish Drop',
                  onPressed: state.isSubmitting ? null : controller.submit,
                  accent: StytchColors.gold,
                  isLoading: state.isSubmitting,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ComposeHeader extends StatelessWidget {
  const _ComposeHeader({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Create thread',
          style: Theme.of(
            context,
          ).textTheme.displayMedium?.copyWith(fontSize: 40),
        ),
        const SizedBox(height: 10),
        Text(
          'A clean posting flow with room for frames, caption, and signal.',
          style: Theme.of(
            context,
          ).textTheme.bodyLarge?.copyWith(color: StytchColors.textDim),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            _HeaderStat(label: 'Frames', value: '$count'),
            const SizedBox(width: 10),
            const _HeaderStat(label: 'Style', value: 'Minimal'),
          ],
        ),
      ],
    );
  }
}

class _HeaderStat extends StatelessWidget {
  const _HeaderStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        border: Border.all(color: StytchColors.borderLight),
      ),
      child: Text(
        '$label  $value',
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: StytchColors.textBright,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, this.trailing});

  final String title;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 0),
      child: Row(
        children: [
          Expanded(
            child: Text(title, style: Theme.of(context).textTheme.titleMedium),
          ),
          if (trailing != null)
            Text(
              trailing!,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: StytchColors.textFaint),
            ),
        ],
      ),
    );
  }
}

class _ChoiceChip extends StatelessWidget {
  const _ChoiceChip({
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
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? StytchColors.gold : StytchColors.black,
          border: Border.all(
            color: selected ? StytchColors.gold : StytchColors.borderLight,
          ),
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: selected ? StytchColors.black : StytchColors.textBright,
          ),
        ),
      ),
    );
  }
}

class _MediaPickerPanel extends StatelessWidget {
  const _MediaPickerPanel({
    required this.imagePaths,
    required this.onAddTap,
    required this.onRemoveTap,
  });

  final List<String> imagePaths;
  final Future<void> Function() onAddTap;
  final ValueChanged<String> onRemoveTap;

  @override
  Widget build(BuildContext context) {
    if (imagePaths.isEmpty) {
      return InkWell(
        onTap: onAddTap,
        child: Container(
          width: double.infinity,
          height: 280,
          margin: const EdgeInsets.fromLTRB(18, 12, 18, 0),
          decoration: BoxDecoration(
            color: StytchColors.black,
            border: Border.all(color: StytchColors.borderLight, width: 1.2),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.add_photo_alternate_outlined,
                color: StytchColors.textBright,
                size: 38,
              ),
              const SizedBox(height: 12),
              Text(
                'Add images',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: StytchColors.textBright,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Pick up to 4 frames for this drop.',
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: StytchColors.textDim),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 188,
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 0),
            scrollDirection: Axis.horizontal,
            itemCount: imagePaths.length + (imagePaths.length < 4 ? 1 : 0),
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              if (index < imagePaths.length) {
                final imagePath = imagePaths[index];
                return _ImagePreviewCard(
                  imagePath: imagePath,
                  onRemoveTap: () => onRemoveTap(imagePath),
                );
              }
              return _AddMoreCard(
                remainingCount: 4 - imagePaths.length,
                onTap: onAddTap,
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 10, 18, 18),
          child: Text(
            '${imagePaths.length}/4 selected',
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: StytchColors.textFaint),
          ),
        ),
      ],
    );
  }
}

class _ImagePreviewCard extends StatelessWidget {
  const _ImagePreviewCard({required this.imagePath, required this.onRemoveTap});

  final String imagePath;
  final VoidCallback onRemoveTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 164,
      child: Stack(
        children: [
          Container(
            height: 170,
            width: 164,
            decoration: BoxDecoration(
              color: StytchColors.black,
              border: Border.all(color: StytchColors.borderLight),
              image: DecorationImage(
                image: FileImage(File(imagePath)),
                fit: BoxFit.cover,
              ),
            ),
          ),
          Positioned(
            top: 8,
            right: 8,
            child: InkWell(
              onTap: onRemoveTap,
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: StytchColors.black.withValues(alpha: 0.88),
                  border: Border.all(color: StytchColors.borderLight),
                ),
                child: const Icon(
                  Icons.close,
                  size: 14,
                  color: StytchColors.textBright,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AddMoreCard extends StatelessWidget {
  const _AddMoreCard({required this.remainingCount, required this.onTap});

  final int remainingCount;
  final Future<void> Function() onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        height: 170,
        width: 164,
        decoration: BoxDecoration(
          color: StytchColors.black,
          border: Border.all(color: StytchColors.borderLight, width: 1.2),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.add, color: StytchColors.textBright, size: 30),
            const SizedBox(height: 10),
            Text(
              'Add more',
              style: Theme.of(
                context,
              ).textTheme.labelLarge?.copyWith(color: StytchColors.textBright),
            ),
            const SizedBox(height: 6),
            Text(
              '$remainingCount slots left',
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: StytchColors.textDim),
            ),
          ],
        ),
      ),
    );
  }
}
