import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/stytch_colors.dart';
import '../../../core/widgets/edge_panel.dart';
import '../../../core/widgets/loading_or_error.dart';
import '../provider/events_providers.dart';

@RoutePage()
class EventsScreen extends ConsumerWidget {
  const EventsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final active = ref.watch(activeEventsProvider);
    final upcoming = ref.watch(upcomingEventsProvider);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 120),
      children: [
        Text(
          'RUNWAYS',
          style: Theme.of(
            context,
          ).textTheme.displayMedium?.copyWith(fontSize: 42),
        ),
        const SizedBox(height: 8),
        Text(
          'Weekly pressure, flash chaos, and long-tail status moments.',
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: StytchColors.textDim),
        ),
        const SizedBox(height: 18),
        Text('ACTIVE', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 10),
        LoadingOrError(
          value: active,
          data: () {
            final items = active.requireValue;
            return Column(
              children: items
                  .map(
                    (event) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: InkWell(
                        onTap: () => context.router.push(
                          EventDetailsRoute(slug: event.slug),
                        ),
                        child: EdgePanel(
                          accent: StytchColors.violet,
                          child: _EventTile(event: event),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            );
          },
        ),
        const SizedBox(height: 12),
        Text('UPCOMING', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 10),
        LoadingOrError(
          value: upcoming,
          data: () {
            final items = upcoming.requireValue;
            return Column(
              children: items
                  .map(
                    (event) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: EdgePanel(
                        accent: StytchColors.borderLight,
                        child: _EventTile(event: event),
                      ),
                    ),
                  )
                  .toList(),
            );
          },
        ),
      ],
    );
  }
}

class _EventTile extends StatelessWidget {
  const _EventTile({required this.event});

  final dynamic event;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(event.title, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        Text(
          event.description,
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: StytchColors.textDim),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            _Badge(label: event.status.toUpperCase(), color: StytchColors.hot),
            const SizedBox(width: 8),
            _Badge(
              label: DateFormat('MMM d').format(event.endsAt ?? DateTime.now()),
              color: StytchColors.cyan,
            ),
          ],
        ),
      ],
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        border: Border.all(color: color),
        color: color.withValues(alpha: 0.1),
      ),
      child: Text(
        label,
        style: Theme.of(
          context,
        ).textTheme.labelSmall?.copyWith(color: color, letterSpacing: 1.1),
      ),
    );
  }
}
