import 'package:flutter_riverpod/flutter_riverpod.dart';

class BuildConfig {
  const BuildConfig({
    required this.appName,
    required this.apiBaseUrl,
    required this.enableMockFallback,
    required this.connectTimeoutMs,
    required this.receiveTimeoutMs,
  });

  final String appName;
  final String apiBaseUrl;
  final bool enableMockFallback;
  final int connectTimeoutMs;
  final int receiveTimeoutMs;

  factory BuildConfig.fromEnvironment() {
    return const BuildConfig(
      appName: String.fromEnvironment('APP_NAME', defaultValue: 'STYTCH'),
      apiBaseUrl: String.fromEnvironment(
        'API_BASE_URL',
        defaultValue: 'http://192.168.0.4:8000/api',
      ),
      enableMockFallback: bool.fromEnvironment(
        'ENABLE_MOCK_FALLBACK',
        defaultValue: false,
      ),
      connectTimeoutMs: int.fromEnvironment(
        'CONNECT_TIMEOUT_MS',
        defaultValue: 12000,
      ),
      receiveTimeoutMs: int.fromEnvironment(
        'RECEIVE_TIMEOUT_MS',
        defaultValue: 12000,
      ),
    );
  }
}

final buildConfigProvider = Provider<BuildConfig>((ref) {
  return BuildConfig.fromEnvironment();
});

abstract final class ApiPaths {
  static const authRegister = '/auth/register/';
  static const authLogin = '/auth/login/';
  static const authLogout = '/auth/logout/';
  static const closetMe = '/closets/me/';
  static const closetSuggestions = '/closets/suggestions/';
  static const stitches = '/stitches/';
  static const media = '/media/';
  static const mediaUploadIntent = '/media/upload-intent/';
  static const mediaCompleteUpload = '/media/complete-upload/';
  static const feedExplore = '/feed/explore/';
  static const feedFollowing = '/feed/following/';
  static const patchesEnsure = '/patches/ensure/';
  static const racks = '/racks/';
  static const events = '/events/';
  static const eventsActive = '/events/active/';
  static const eventsUpcoming = '/events/upcoming/';
  static const notifications = '/notifications/';

  static String stitchLike(int stitchId) => '/stitches/$stitchId/like/';
  static String stitchRack(int stitchId) => '/stitches/$stitchId/rack/';
  static String stitchDetail(int stitchId) => '/stitches/$stitchId/';
  static String rackItems(int rackId) => '/racks/$rackId/items/';
  static String rackItem(int rackId, int stitchId) =>
      '/racks/$rackId/items/$stitchId/';
}
