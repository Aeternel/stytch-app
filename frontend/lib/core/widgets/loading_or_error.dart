import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../network/app_error.dart';
import '../theme/stytch_colors.dart';

class LoadingOrError extends StatelessWidget {
  const LoadingOrError({super.key, required this.value, required this.data});

  final AsyncValue value;
  final Widget Function() data;

  @override
  Widget build(BuildContext context) {
    return value.when(
      data: (_) => data(),
      loading: () => const Center(
        child: CircularProgressIndicator(color: StytchColors.gold),
      ),
      error: (error, _) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            readableError(error),
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: StytchColors.red),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
