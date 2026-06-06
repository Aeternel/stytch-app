import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/stytch_colors.dart';
import '../../../core/widgets/edge_panel.dart';
import '../../../core/widgets/loading_or_error.dart';
import '../provider/notifications_provider.dart';

@RoutePage()
class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(notificationsProvider);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 120),
      children: [
        Row(
          children: [
            IconButton(
              onPressed: () => AutoTabsRouter.of(context).setActiveIndex(0),
              icon: const Icon(Icons.arrow_back_ios_new_rounded),
            ),
            const SizedBox(width: 8),
            Text(
              'Alerts',
              style: Theme.of(
                context,
              ).textTheme.displaySmall?.copyWith(fontSize: 34),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'Everything worth your attention, nothing extra.',
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: StytchColors.textDim),
        ),
        const SizedBox(height: 18),
        LoadingOrError(
          value: items,
          data: () {
            return Column(
              children: items.requireValue
                  .map(
                    (item) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: EdgePanel(
                        accent: item.isRead
                            ? StytchColors.borderLight
                            : StytchColors.green,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.type.toUpperCase(),
                              style: Theme.of(context).textTheme.labelLarge
                                  ?.copyWith(
                                    color: item.isRead
                                        ? StytchColors.textDim
                                        : StytchColors.green,
                                  ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              item.metadata['message'] as String? ??
                                  'No message',
                              style: Theme.of(context).textTheme.bodyLarge,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              item.createdAt == null
                                  ? 'Just now'
                                  : DateFormat(
                                      'MMM d • h:mm a',
                                    ).format(item.createdAt!),
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: StytchColors.textFaint),
                            ),
                          ],
                        ),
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
