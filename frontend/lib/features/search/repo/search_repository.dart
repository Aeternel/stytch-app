import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/config/build_config.dart';
import '../../../core/network/base_repository.dart';
import '../model/search_user.dart';

part 'search_repository.g.dart';

class SearchRepository extends BaseRepository {
  SearchRepository(super.ref);

  Future<List<SearchUser>> fetchSuggestions({String query = ''}) async {
    final response = await dio.get(
      ApiPaths.closetSuggestions,
      queryParameters: {if (query.trim().isNotEmpty) 'q': query.trim()},
    );
    return unwrapResults(
      response.data,
    ).map((item) => SearchUser.fromJson(item as Map<String, dynamic>)).toList();
  }
}

@riverpod
SearchRepository searchRepository(Ref ref) => SearchRepository(ref);
