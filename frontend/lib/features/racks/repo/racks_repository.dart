import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/config/build_config.dart';
import '../../../core/network/base_repository.dart';
import '../../../core/utils/demo_data.dart';
import '../model/rack_collection.dart';

part 'racks_repository.g.dart';

class RacksRepository extends BaseRepository {
  RacksRepository(super.ref);

  Future<List<RackCollection>> fetchMyRacks() {
    return guard(
      request: () async {
        final response = await dio.get(ApiPaths.racks);
        return unwrapResults(response.data)
            .map(
              (item) => RackCollection.fromJson(item as Map<String, dynamic>),
            )
            .toList();
      },
      fallback: DemoData.racks,
    );
  }
}

@riverpod
RacksRepository racksRepository(Ref ref) => RacksRepository(ref);
