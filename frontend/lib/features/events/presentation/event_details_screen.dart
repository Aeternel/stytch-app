import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/stytch_colors.dart';
import '../../../core/widgets/edge_panel.dart';
import '../../../core/widgets/edge_scaffold.dart';
import '../../../core/widgets/loading_or_error.dart';
import '../provider/events_providers.dart';

@RoutePage()
class EventDetailsScreen extends ConsumerWidget {
  const EventDetailsScreen({super.key, required this.slug});

  final String slug;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final event = ref.watch(eventDetailsProvider(slug));

    return EdgeScaffold(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          IconButton(
            onPressed: () => context.router.maybePop(),
            icon: const Icon(Icons.arrow_back),
          ),
          const SizedBox(height: 8),
          LoadingOrError(
            value: event,
            data: () {
              final item = event.requireValue;
              return EdgePanel(
                accent: StytchColors.violet,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      item.description,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: StytchColors.textDim,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Ends ${DateFormat('EEE, MMM d').format(item.endsAt ?? DateTime.now())}',
                      style: Theme.of(
                        context,
                      ).textTheme.labelLarge?.copyWith(color: StytchColors.hot),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'LEADERBOARD',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 12),
                    ...item.leaderboard.asMap().entries.map(
                      (entry) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: StytchColors.panelElevated,
                            border: Border.all(
                              color: entry.key == 0
                                  ? StytchColors.hot
                                  : StytchColors.borderLight,
                            ),
                          ),
                          child: Text(
                            '${entry.key + 1}. ${entry.value}',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
