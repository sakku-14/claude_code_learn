import 'package:claude_code_learn/controllers/auth_controller.dart';
import 'package:claude_code_learn/controllers/session_expired_controller.dart';
import 'package:claude_code_learn/core/logging/app_logger.dart';
import 'package:claude_code_learn/core/network/api_error_message.dart';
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
    final emailController = useTextEditingController();
    final passwordController = useTextEditingController();

    final authAsync = ref.watch(authControllerProvider);

    // セッション切れで戻された場合のみ、表示時に 1 回だけ理由を伝える。
    useEffect(() {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!context.mounted) return;
        if (ref.read(sessionExpiredControllerProvider.notifier).consume()) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('セッションの有効期限が切れました。再度ログインしてください')),
          );
        }
      });
      return null;
    }, const []);

    ref.listen<AsyncValue<User?>>(authControllerProvider, (prev, next) {
      next.whenOrNull(
        data: (user) {
          if (user != null) const Tab1Route().go(context);
        },
        error: (e, st) {
          appLogger.w('Login failed', error: e, stackTrace: st);
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(apiErrorMessage(e))));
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
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(labelText: 'メールアドレス'),
                validator: authValidators.email,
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
                                emailController.text,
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
