import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/stytch_colors.dart';
import '../../../core/widgets/loading_or_error.dart';
import '../../racks/model/rack_collection.dart';
import '../../racks/provider/racks_provider.dart';

@RoutePage()
class ClosetScreen extends ConsumerWidget {
  const ClosetScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final racks = ref.watch(myRacksProvider);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 112),
      children: [
        SizedBox(
          width: double.infinity,
          child: Text(
            'Closet',
            textAlign: TextAlign.center,
            style: GoogleFonts.michroma(
              textStyle: Theme.of(context).textTheme.titleLarge,
              color: StytchColors.textBright,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Your saved categories, ready to sort, revisit, and show off when you want.',
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: StytchColors.textDim),
        ),
        const SizedBox(height: 20),
        LoadingOrError(
          value: racks,
          data: () {
            final items = racks.requireValue;
            return Column(
              children: [
                for (final rack in items) ...[
                  _ClosetCard(
                    rack: rack,
                    onTap: () =>
                        context.router.push(RackDetailsRoute(rack: rack)),
                  ),
                  const SizedBox(height: 14),
                ],
              ],
            );
          },
        ),
      ],
    );
  }
}

class _ClosetCard extends StatelessWidget {
  const _ClosetCard({required this.rack, required this.onTap});

  final RackCollection rack;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: StytchColors.black.withValues(alpha: 0.42),
          borderRadius: BorderRadius.zero,
          border: Border.all(color: StytchColors.borderFaint),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 84,
              height: 108,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.zero,
                color: StytchColors.panel,
                border: Border.all(color: StytchColors.borderFaint),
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
                        Icons.checkroom_outlined,
                        color: StytchColors.textBright,
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          rack.name,
                          style: GoogleFonts.michroma(
                            textStyle: Theme.of(context).textTheme.titleLarge,
                            color: StytchColors.textBright,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Text(
                        '${rack.stitchCount}',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: StytchColors.textBright,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${rack.isPublic ? 'Public' : 'Private'} collection',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: StytchColors.textFaint,
                    ),
                  ),
                  if (rack.description.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Text(
                      rack.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: StytchColors.textDim,
                        height: 1.4,
                      ),
                    ),
                  ],
                  if (rack.previewCaptions.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    for (final caption in rack.previewCaptions.take(2)) ...[
                      Text(
                        caption,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: StytchColors.textLight,
                        ),
                      ),
                      if (caption != rack.previewCaptions.take(2).last)
                        const SizedBox(height: 6),
                    ],
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
