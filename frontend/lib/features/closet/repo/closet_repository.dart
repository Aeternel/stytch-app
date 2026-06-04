import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/config/build_config.dart';
import '../../../core/network/base_repository.dart';
import '../../../core/utils/demo_data.dart';
import '../model/closet_profile.dart';

part 'closet_repository.g.dart';

class ClosetRepository extends BaseRepository {
  ClosetRepository(super.ref);

  Future<ClosetProfile> fetchMyCloset() {
    return guard(
      request: () async {
        final response = await dio.get(ApiPaths.closetMe);
        return ClosetProfile.fromJson(asMap(response.data));
      },
      fallback: DemoData.closet,
    );
  }
}

@riverpod
ClosetRepository closetRepository(Ref ref) => ClosetRepository(ref);
