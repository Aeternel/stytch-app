import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/build_config.dart';
import 'api_client.dart';
import 'app_error.dart';

abstract class BaseRepository {
  BaseRepository(this.ref);

  final Ref ref;

  Dio get dio => ref.read(apiClientProvider);
  BuildConfig get config => ref.read(buildConfigProvider);

  Future<T> guard<T>({
    required Future<T> Function() request,
    FutureOr<T> Function()? fallback,
  }) async {
    try {
      return await request();
    } catch (error) {
      if (config.enableMockFallback && fallback != null) {
        return await fallback();
      }
      throw appErrorFrom(error);
    }
  }

  List<dynamic> unwrapResults(dynamic payload) {
    if (payload is Map<String, dynamic> && payload['results'] is List) {
      return payload['results'] as List<dynamic>;
    }
    if (payload is List) {
      return payload;
    }
    return const [];
  }

  Map<String, dynamic> asMap(dynamic payload) {
    if (payload is Map<String, dynamic>) {
      return payload;
    }
    return const {};
  }
}
