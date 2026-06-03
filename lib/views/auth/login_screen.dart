import 'package:claude_code_learn/controllers/auth_controller.dart';
import 'package:claude_code_learn/core/router/app_router.dart';
import 'package:claude_code_learn/core/validators/auth_validators.dart';
import 'package:claude_code_learn/models/user.dart';
import 'package:claude_code_learn/views/auth/widgets/password_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

class LoginScreen extends HookConsumerWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final formKey = useMemoized(() => GlobalKey<FormState>());
    final usernameController = useTextEditingController();
    final passwordController = useTextEditingController();

    final authAsync = ref.watch(authControllerProvider);

    ref.listen<AsyncValue<User?>>(authControllerProvider, (prev, next) {
      next.whenOrNull(
        data: (user) {
          if (user != null) const Tab1Route().go(context);
        },
        error: (e, st) {
          print('>>>>>>>>>>> Login failed: $e\n $st');
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(e.toString())));
        },
      );
    });

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('ログイン'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 16),
              TextFormField(
                controller: usernameController,
                keyboardType: TextInputType.text,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(labelText: 'ユーザー名'),
                validator: authValidators.username,
              ),
              const SizedBox(height: 16),
              PasswordField(
                controller: passwordController,
                textInputAction: TextInputAction.done,
                validator: authValidators.password,
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: authAsync.isLoading
                    ? null
                    : () {
                        if (formKey.currentState!.validate()) {
                          ref
                              .read(authControllerProvider.notifier)
                              .login(
                                usernameController.text,
                                passwordController.text,
                              );
                        }
                      },
                child: authAsync.isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('ログイン'),
              ),
              TextButton(
                onPressed: () => const SignUpRoute().push(context),
                child: const Text('新規登録はこちら'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
