import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/config/build_config.dart';
import '../../../core/network/base_repository.dart';
import '../../../core/utils/demo_data.dart';
import '../model/runway_event.dart';

part 'events_repository.g.dart';

class EventsRepository extends BaseRepository {
  EventsRepository(super.ref);

  Future<List<RunwayEvent>> fetchActiveEvents() {
    return guard(
      request: () async {
        final response = await dio.get(ApiPaths.eventsActive);
        return unwrapResults(response.data)
            .map((item) => RunwayEvent.fromJson(item as Map<String, dynamic>))
            .toList();
      },
      fallback: DemoData.events,
    );
  }

  Future<List<RunwayEvent>> fetchUpcomingEvents() {
    return guard(
      request: () async {
        final response = await dio.get(ApiPaths.eventsUpcoming);
        return unwrapResults(response.data)
            .map((item) => RunwayEvent.fromJson(item as Map<String, dynamic>))
            .toList();
      },
      fallback: DemoData.events,
    );
  }

  Future<RunwayEvent> fetchEvent(String slug) {
    return guard(
      request: () async {
        final response = await dio.get('${ApiPaths.events}$slug/');
        return RunwayEvent.fromJson(asMap(response.data));
      },
      fallback: () =>
          DemoData.events().firstWhere((event) => event.slug == slug),
    );
  }
}

@riverpod
EventsRepository eventsRepository(Ref ref) => EventsRepository(ref);
