import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/config/build_config.dart';
import '../../../core/network/base_repository.dart';
import '../../../core/utils/demo_data.dart';
import '../model/app_notification.dart';

part 'notifications_repository.g.dart';

class NotificationsRepository extends BaseRepository {
  NotificationsRepository(super.ref);

  Future<List<AppNotification>> fetchNotifications() {
    return guard(
      request: () async {
        final response = await dio.get(ApiPaths.notifications);
        return unwrapResults(response.data)
            .map(
              (item) => AppNotification.fromJson(item as Map<String, dynamic>),
            )
            .toList();
      },
      fallback: DemoData.notifications,
    );
  }
}

@riverpod
NotificationsRepository notificationsRepository(Ref ref) {
  return NotificationsRepository(ref);
}
