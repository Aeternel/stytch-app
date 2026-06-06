import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/config/build_config.dart';
import '../../../core/network/base_repository.dart';
import '../../../core/network/token_store.dart';
import '../model/auth_session.dart';

part 'auth_repository.g.dart';

class AuthRepository extends BaseRepository {
  AuthRepository(super.ref);

  TokenStore get tokenStore => ref.read(tokenStoreProvider);

  Future<AuthSession?> restoreSession() => tokenStore.readSession();

  Future<AuthSession> login({
    required String username,
    required String password,
  }) {
    return guard(
      request: () async {
        final response = await dio.post(
          ApiPaths.authLogin,
          data: {'username': username, 'password': password},
        );
        final session = AuthSession.fromJson(asMap(response.data));
        await tokenStore.writeSession(session);
        return session;
      },
      fallback: () async {
        final session = AuthSession(
          accessToken: 'demo-access',
          refreshToken: 'demo-refresh',
          username: username,
        );
        await tokenStore.writeSession(session);
        return session;
      },
    );
  }

  Future<AuthSession> register({
    required String username,
    required String email,
    required String password,
    required String pronouns,
  }) {
    return guard(
      request: () async {
        final response = await dio.post(
          ApiPaths.authRegister,
          data: {
            'username': username,
            'email': email,
            'password': password,
            'pronouns': pronouns,
          },
        );
        final session = AuthSession.fromJson(asMap(response.data));
        await tokenStore.writeSession(session);
        return session;
      },
      fallback: () async {
        final session = AuthSession(
          accessToken: 'demo-access',
          refreshToken: 'demo-refresh',
          username: username,
        );
        await tokenStore.writeSession(session);
        return session;
      },
    );
  }

  Future<void> logout() async {
    await guard<void>(
      request: () async {
        final session = await tokenStore.readSession();
        await dio.post(
          ApiPaths.authLogout,
          data: {'refresh': session?.refreshToken},
        );
      },
      fallback: () {},
    );
    await tokenStore.clear();
  }
}

@riverpod
AuthRepository authRepository(Ref ref) => AuthRepository(ref);
