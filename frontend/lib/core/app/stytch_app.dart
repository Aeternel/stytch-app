import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../router/app_router.dart';
import '../theme/stytch_theme.dart';

class StytchApp extends ConsumerStatefulWidget {
  const StytchApp({super.key});

  @override
  ConsumerState<StytchApp> createState() => _StytchAppState();
}

class _StytchAppState extends ConsumerState<StytchApp> {
  late final AppRouter _router;

  @override
  void initState() {
    super.initState();
    _router = AppRouter();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'STYTCH',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.dark,
      darkTheme: StytchTheme.dark(),
      routerConfig: _router.config(),
    );
  }
}
