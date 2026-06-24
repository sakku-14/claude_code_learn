import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:claude_code_learn/controllers/auth_controller.dart';
import 'package:claude_code_learn/controllers/splash_controller.dart';
import 'package:claude_code_learn/core/router/app_router.dart';
import 'package:claude_code_learn/models/user.dart';

class SplashScreen extends HookConsumerWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // スプラッシュ表示完了 かつ セッション復元（authController）完了の
    // 両方が揃ってから遷移先を決める。
    void routeIfReady() {
      final splashDone = ref.read(splashInitProvider).hasValue;
      final auth = ref.read(authControllerProvider);
      if (!splashDone || auth.isLoading) return;
      final User? user = auth.value;
      if (user != null) {
        const Tab1Route().go(context);
      } else {
        const LoginRoute().go(context);
      }
    }

    ref.listen<AsyncValue<void>>(
      splashInitProvider,
      (prev, next) => routeIfReady(),
    );
    ref.listen<AsyncValue<User?>>(
      authControllerProvider,
      (prev, next) => routeIfReady(),
    );

    final splashAsync = ref.watch(splashInitProvider);

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.primary,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.calculate_outlined,
              size: 80,
              color: Theme.of(context).colorScheme.onPrimary,
            ),
            const SizedBox(height: 24),
            Text(
              'Counter App',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onPrimary,
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 48),
            splashAsync.when(
              data: (_) => const SizedBox.shrink(),
              loading: () => CircularProgressIndicator(
                color: Theme.of(context).colorScheme.onPrimary,
              ),
              error: (e, _) => Text(
                'Error: $e',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
