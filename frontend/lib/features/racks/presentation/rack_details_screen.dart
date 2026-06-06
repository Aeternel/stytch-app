import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/stytch_colors.dart';
import '../../../core/widgets/stitch_grid_tile.dart';
import '../model/rack_collection.dart';

@RoutePage()
class RackDetailsScreen extends StatelessWidget {
  const RackDetailsScreen({super.key, required this.rack});

  final RackCollection rack;

  @override
  Widget build(BuildContext context) {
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
          rack.name,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: StytchColors.textBright,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          if (rack.description.isNotEmpty)
            Text(
              rack.description,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: StytchColors.textDim,
                height: 1.45,
              ),
            ),
          const SizedBox(height: 10),
          Text(
            '${rack.isPublic ? 'Public' : 'Private'} · ${rack.stitchCount} posts',
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: StytchColors.textFaint),
          ),
          const SizedBox(height: 18),
          if (rack.items.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 56),
              child: Text(
                'Nothing saved here yet.',
                textAlign: TextAlign.center,
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: StytchColors.textDim),
              ),
            )
          else
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: rack.items.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 2,
                mainAxisSpacing: 2,
              ),
              itemBuilder: (context, index) {
                final item = rack.items[index];
                return StitchGridTile(
                  imageUrl: item.thumbnailUrl,
                  viewCount: item.viewCount,
                  onTap: () => context.router.push(
                    StitchDetailRoute(stitchId: item.stitchId),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}
