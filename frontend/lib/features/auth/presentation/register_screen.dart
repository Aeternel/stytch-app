import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/app_error.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/stytch_colors.dart';
import '../../../core/widgets/edge_button.dart';
import '../../../core/widgets/edge_scaffold.dart';
import '../provider/auth_controller.dart';

@RoutePage()
class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _pronounsController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _obscureText = true;

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _pronounsController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    await ref
        .read(authControllerProvider.notifier)
        .register(
          username: _usernameController.text.trim(),
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
          pronouns: _pronounsController.text.trim(),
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
          IconButton(
            alignment: Alignment.centerLeft,
            padding: EdgeInsets.zero,
            onPressed: () => context.router.maybePop(),
            icon: const Icon(Icons.arrow_back, color: StytchColors.textBright),
          ),
          const SizedBox(height: 8),
          Text(
            'Create account',
            style: Theme.of(
              context,
            ).textTheme.displayMedium?.copyWith(fontSize: 42),
          ),
          const SizedBox(height: 12),
          Text(
            'Own the handle. Set the signal. Start dropping looks.',
            style: Theme.of(
              context,
            ).textTheme.bodyLarge?.copyWith(color: StytchColors.textLight),
          ),
          const SizedBox(height: 24),
          Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _usernameController,
                  decoration: const InputDecoration(
                    labelText: 'Username',
                    hintText: 'minimum 3 characters',
                  ),
                  validator: (value) =>
                      (value == null || value.trim().length < 3)
                      ? 'Minimum 3 characters.'
                      : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _emailController,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    hintText: 'name@example.com',
                  ),
                  validator: (value) => (value == null || !value.contains('@'))
                      ? 'Enter a valid email.'
                      : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _passwordController,
                  obscureText: _obscureText,
                  decoration: InputDecoration(
                    labelText: 'Password',
                    hintText: 'minimum 8 characters',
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
                      ? 'Minimum 8 characters.'
                      : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _pronounsController,
                  decoration: const InputDecoration(
                    labelText: 'Pronouns',
                    hintText: 'she/her, he/him, they/them, ...',
                  ),
                ),
                const SizedBox(height: 28),
                EdgeButton(
                  label: 'Create Account',
                  onPressed: authState.isLoading ? null : _submit,
                  accent: StytchColors.gold,
                  isLoading: authState.isLoading,
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Text(
                'Already have access?',
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: StytchColors.textDim),
              ),
              const SizedBox(width: 8),
              TextButton(
                onPressed: () => context.router.maybePop(),
                child: const Text('Log in'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
