import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../model/rack_collection.dart';
import '../repo/racks_repository.dart';

part 'racks_provider.g.dart';

@riverpod
Future<List<RackCollection>> myRacks(Ref ref) {
  return ref.watch(racksRepositoryProvider).fetchMyRacks();
}
