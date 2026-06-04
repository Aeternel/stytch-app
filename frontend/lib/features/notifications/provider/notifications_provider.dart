import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../model/app_notification.dart';
import '../repo/notifications_repository.dart';

part 'notifications_provider.g.dart';

@riverpod
Future<List<AppNotification>> notifications(Ref ref) {
  return ref.watch(notificationsRepositoryProvider).fetchNotifications();
}
