import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/app_error.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/stytch_colors.dart';
import '../../../core/widgets/edge_button.dart';
import '../../../core/widgets/edge_scaffold.dart';
import '../../../core/widgets/glitch_wordmark.dart';
import '../provider/auth_controller.dart';

@RoutePage()
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _obscureText = true;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    await ref
        .read(authControllerProvider.notifier)
        .login(
          username: _usernameController.text.trim(),
          password: _passwordController.text.trim(),
        );
    final state = ref.read(authControllerProvider);
    if (state.hasError && mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(readableError(state.error!))));
    } else if (mounted) {
      context.router.replace(const ShellRoute());
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);

    return EdgeScaffold(
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const SizedBox(height: 56),
          const GlitchWordmark(size: 48, accent: StytchColors.textBright),
          const SizedBox(height: 28),
          Text(
            'Log in',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              color: StytchColors.textBright,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Daily identity for people who dress like they mean it.',
            style: Theme.of(
              context,
            ).textTheme.bodyLarge?.copyWith(color: StytchColors.textDim),
          ),
          const SizedBox(height: 28),
          Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _usernameController,
                  decoration: const InputDecoration(
                    labelText: 'Username',
                    hintText: 'closet id',
                  ),
                  validator: (value) => (value == null || value.trim().isEmpty)
                      ? 'Username is required.'
                      : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _passwordController,
                  obscureText: _obscureText,
                  decoration: InputDecoration(
                    labelText: 'Password',
                    hintText: '8+ characters',
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscureText ? Icons.visibility_off : Icons.visibility,
                        color: StytchColors.textDim,
                      ),
                      onPressed: () {
                        setState(() => _obscureText = !_obscureText);
                      },
                    ),
                  ),
                  validator: (value) => (value == null || value.length < 8)
                      ? 'Password must be at least 8 characters.'
                      : null,
                ),
                const SizedBox(height: 28),
                EdgeButton(
                  label: 'Log In',
                  onPressed: authState.isLoading ? null : _submit,
                  accent: StytchColors.gold,
                  isLoading: authState.isLoading,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Text(
                'New here?',
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: StytchColors.textDim),
              ),
              const SizedBox(width: 8),
              TextButton(
                onPressed: () => context.router.push(const RegisterRoute()),
                child: const Text('Create account'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
