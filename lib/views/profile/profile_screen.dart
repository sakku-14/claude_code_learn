import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'package:claude_code_learn/controllers/auth_controller.dart';
import 'package:claude_code_learn/core/network/api_error_message.dart';
import 'package:claude_code_learn/core/router/app_router.dart';
import 'package:claude_code_learn/models/user.dart';

class ProfileScreen extends HookConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authAsync = ref.watch(authControllerProvider);

    // ログアウト・退会後のログイン画面への遷移は GoRouter の redirect が行う。
    ref.listen<AsyncValue<User?>>(authControllerProvider, (prev, next) {
      next.whenOrNull(
        error: (e, _) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(apiErrorMessage(e))),
          );
        },
      );
    });

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('プロフィール'),
      ),
      body: authAsync.when(
        data: (user) {
          if (user == null) {
            return const Center(child: Text('ログインしていません'));
          }
          return _ProfileBody(user: user);
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(apiErrorMessage(e))),
      ),
    );
  }
}

class _ProfileBody extends ConsumerWidget {
  const _ProfileBody({required this.user});

  final User user;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        ListTile(
          leading: const Icon(Icons.person_outline),
          title: const Text('名前'),
          subtitle: Text(user.name),
          trailing: const Icon(Icons.edit_outlined),
          onTap: () => const ProfileEditRoute().push(context),
        ),
        ListTile(
          leading: const Icon(Icons.email_outlined),
          title: const Text('メールアドレス'),
          subtitle: Text(user.email),
        ),
        const SizedBox(height: 32),
        FilledButton.icon(
          onPressed: () => _confirmLogout(context, ref),
          icon: const Icon(Icons.logout),
          label: const Text('ログアウト'),
        ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: () => _confirmDelete(context, ref),
          style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
          icon: const Icon(Icons.delete_outline),
          label: const Text('退会する'),
        ),
      ],
    );
  }

  Future<void> _confirmLogout(BuildContext context, WidgetRef ref) async {
    final ok = await _confirm(
      context,
      title: 'ログアウト',
      message: 'ログアウトしますか？',
      confirmLabel: 'ログアウト',
    );
    if (ok) {
      await ref.read(authControllerProvider.notifier).logout();
    }
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final ok = await _confirm(
      context,
      title: '退会',
      message: '退会するとアカウントは削除されます。よろしいですか？',
      confirmLabel: '退会する',
      destructive: true,
    );
    if (ok) {
      await ref.read(authControllerProvider.notifier).deleteAccount();
    }
  }

  Future<bool> _confirm(
    BuildContext context, {
    required String title,
    required String message,
    required String confirmLabel,
    bool destructive = false,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('キャンセル'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: destructive
                ? TextButton.styleFrom(foregroundColor: Colors.red)
                : null,
            child: Text(confirmLabel),
          ),
        ],
      ),
    );
    return result ?? false;
  }
}
