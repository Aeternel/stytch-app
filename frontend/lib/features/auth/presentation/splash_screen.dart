import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/stytch_colors.dart';
import '../../../core/widgets/edge_panel.dart';
import '../../../core/widgets/edge_scaffold.dart';
import '../../../core/widgets/glitch_wordmark.dart';
import '../provider/auth_controller.dart';

@RoutePage()
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(milliseconds: 1100), _bootstrap);
  }

  Future<void> _bootstrap() async {
    final session = await ref.read(authControllerProvider.future);
    if (!mounted) {
      return;
    }
    if (session == null) {
      context.router.replace(const LoginRoute());
    } else {
      context.router.replace(const ShellRoute());
    }
  }

  @override
  Widget build(BuildContext context) {
    return EdgeScaffold(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: EdgePanel(
            accent: StytchColors.gold,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const GlitchWordmark(size: 56),
                const SizedBox(height: 24),
                Text(
                  'THREAD. DROP. RUNWAY.',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: StytchColors.textHeading,
                    letterSpacing: 2.1,
                  ),
                ),
                const SizedBox(height: 20),
                const SizedBox(
                  height: 22,
                  width: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.2,
                    color: StytchColors.gold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
