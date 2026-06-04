import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/stytch_colors.dart';
import '../../../core/widgets/edge_panel.dart';
import '../../../core/widgets/edge_scaffold.dart';
import '../model/rack_collection.dart';

@RoutePage()
class RackDetailsScreen extends StatelessWidget {
  const RackDetailsScreen({super.key, required this.rack});

  final RackCollection rack;

  @override
  Widget build(BuildContext context) {
    return EdgeScaffold(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          IconButton(
            onPressed: () => context.router.maybePop(),
            icon: const Icon(Icons.arrow_back),
          ),
          const SizedBox(height: 8),
          EdgePanel(
            accent: StytchColors.hot,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  rack.name,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  rack.description,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyLarge?.copyWith(color: StytchColors.textDim),
                ),
                const SizedBox(height: 18),
                ...rack.previewCaptions.map(
                  (caption) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: StytchColors.panelElevated,
                        border: Border.all(color: StytchColors.borderLight),
                      ),
                      child: Text(caption),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
