import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../model/runway_event.dart';
import '../repo/events_repository.dart';

part 'events_providers.g.dart';

@riverpod
Future<List<RunwayEvent>> activeEvents(Ref ref) {
  return ref.watch(eventsRepositoryProvider).fetchActiveEvents();
}

@riverpod
Future<List<RunwayEvent>> upcomingEvents(Ref ref) {
  return ref.watch(eventsRepositoryProvider).fetchUpcomingEvents();
}

@riverpod
Future<RunwayEvent> eventDetails(Ref ref, String slug) {
  return ref.watch(eventsRepositoryProvider).fetchEvent(slug);
}
