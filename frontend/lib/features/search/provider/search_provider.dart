import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../model/search_user.dart';
import '../repo/search_repository.dart';

part 'search_provider.g.dart';

@riverpod
Future<List<SearchUser>> searchUsers(SearchUsersRef ref, String query) {
  return ref.watch(searchRepositoryProvider).fetchSuggestions(query: query);
}
