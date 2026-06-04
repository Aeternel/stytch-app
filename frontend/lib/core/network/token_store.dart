import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/auth/model/auth_session.dart';

class TokenStore {
  static const _accessKey = 'session.access';
  static const _refreshKey = 'session.refresh';
  static const _usernameKey = 'session.username';

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  Future<AuthSession?> readSession() async {
    final prefs = await _prefs;
    final access = prefs.getString(_accessKey);
    final refresh = prefs.getString(_refreshKey);
    final username = prefs.getString(_usernameKey);
    if (access == null || refresh == null || username == null) {
      return null;
    }
    return AuthSession(
      accessToken: access,
      refreshToken: refresh,
      username: username,
    );
  }

  Future<void> writeSession(AuthSession session) async {
    final prefs = await _prefs;
    await prefs.setString(_accessKey, session.accessToken);
    await prefs.setString(_refreshKey, session.refreshToken);
    await prefs.setString(_usernameKey, session.username);
  }

  Future<void> clear() async {
    final prefs = await _prefs;
    await prefs.remove(_accessKey);
    await prefs.remove(_refreshKey);
    await prefs.remove(_usernameKey);
  }
}

final tokenStoreProvider = Provider<TokenStore>((ref) => TokenStore());
