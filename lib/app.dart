import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:claude_code_learn/core/router/app_router.dart';
import 'package:claude_code_learn/core/theme/app_theme.dart';

class App extends ConsumerWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: 'Counter App',
      theme: AppTheme.light(),
      routerConfig: router,
    );
  }
}
