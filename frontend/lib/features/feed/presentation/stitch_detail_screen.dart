import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/stytch_colors.dart';
import '../../../core/widgets/loading_or_error.dart';
import '../model/feed_stitch.dart';
import '../provider/stitch_detail_provider.dart';
import 'stitch_card.dart';

@RoutePage()
class StitchDetailScreen extends ConsumerWidget {
  const StitchDetailScreen({
    super.key,
    required this.stitchId,
    this.initialStitch,
  });

  final int stitchId;
  final FeedStitch? initialStitch;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stitchAsync = ref.watch(stitchDetailProvider(stitchId));

    return Scaffold(
      backgroundColor: StytchColors.black,
      appBar: AppBar(
        backgroundColor: StytchColors.black,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          onPressed: () => context.router.maybePop(),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: Text(
          'Post',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: StytchColors.textBright,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: stitchAsync.when(
        data: (stitch) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            StitchCard(
              stitch: stitch,
              enableNavigation: false,
              showBottomBorder: false,
            ),
          ],
        ),
        loading: () {
          if (initialStitch != null) {
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: [
                StitchCard(
                  stitch: initialStitch!,
                  enableNavigation: false,
                  showBottomBorder: false,
                ),
              ],
            );
          }
          return const Center(
            child: CircularProgressIndicator(color: StytchColors.gold),
          );
        },
        error: (error, stackTrace) {
          if (initialStitch != null) {
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: [
                StitchCard(
                  stitch: initialStitch!,
                  enableNavigation: false,
                  showBottomBorder: false,
                ),
              ],
            );
          }
          return LoadingOrError(
            value: stitchAsync,
            data: () => const SizedBox.shrink(),
          );
        },
      ),
    );
  }
}
