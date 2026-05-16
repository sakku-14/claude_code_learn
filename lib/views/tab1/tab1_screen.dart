import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'package:claude_code_learn/core/router/app_router.dart';

class Tab1Screen extends HookConsumerWidget {
  const Tab1Screen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('Tab 1'),
      ),
      body: Center(
        child: FilledButton(
          onPressed: () => const PostRoute(id: 1).push(context),
          child: const Text('Open Post'),
        ),
      ),
    );
  }
}
