import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'package:claude_code_learn/core/router/app_router.dart';

class Tab4Screen extends HookConsumerWidget {
  const Tab4Screen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('Tab 4'),
      ),
      body: Center(
        child: FilledButton.icon(
          onPressed: () => const ProfileRoute().push(context),
          icon: const Icon(Icons.person),
          label: const Text('プロフィール'),
        ),
      ),
    );
  }
}
