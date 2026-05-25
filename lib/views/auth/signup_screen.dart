import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'package:claude_code_learn/controllers/auth_controller.dart';
import 'package:claude_code_learn/core/router/app_router.dart';
import 'package:claude_code_learn/core/validators/auth_validators.dart';
import 'package:claude_code_learn/models/user.dart';
import 'package:claude_code_learn/views/auth/widgets/password_field.dart';

class SignUpScreen extends HookConsumerWidget {
  const SignUpScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final formKey = useMemoized(() => GlobalKey<FormState>());
    final lastNameController = useTextEditingController();
    final firstNameController = useTextEditingController();
    final ageController = useTextEditingController();
    final emailController = useTextEditingController();
    final passwordController = useTextEditingController();
    final confirmPasswordController = useTextEditingController();

    final authAsync = ref.watch(authControllerProvider);

    ref.listen<AsyncValue<User?>>(authControllerProvider, (prev, next) {
      next.whenOrNull(
        data: (user) {
          if (user != null) const Tab1Route().go(context);
        },
        error: (e, _) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(e.toString())),
          );
        },
      );
    });

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('新規登録'),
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
                controller: lastNameController,
                keyboardType: TextInputType.name,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(labelText: '姓'),
                validator: authValidators.lastName,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: firstNameController,
                keyboardType: TextInputType.name,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(labelText: '名'),
                validator: authValidators.firstName,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: ageController,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(labelText: '年齢'),
                validator: authValidators.age,
              ),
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
                textInputAction: TextInputAction.next,
                validator: authValidators.password,
              ),
              const SizedBox(height: 16),
              PasswordField(
                controller: confirmPasswordController,
                labelText: 'パスワード（確認）',
                textInputAction: TextInputAction.done,
                validator: authValidators.confirmPassword(passwordController),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: authAsync.isLoading
                    ? null
                    : () {
                        if (formKey.currentState!.validate()) {
                          ref.read(authControllerProvider.notifier).signUp(
                                firstName: firstNameController.text,
                                lastName: lastNameController.text,
                                age: int.parse(ageController.text),
                                email: emailController.text,
                                password: passwordController.text,
                              );
                        }
                      },
                child: authAsync.isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('登録'),
              ),
              TextButton(
                onPressed: () => context.canPop()
                    ? context.pop()
                    : const LoginRoute().go(context),
                child: const Text('すでにアカウントをお持ちの方はログイン'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
