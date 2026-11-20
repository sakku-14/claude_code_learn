import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'package:claude_code_learn/controllers/auth_controller.dart';
import 'package:claude_code_learn/controllers/profile_edit_controller.dart';
import 'package:claude_code_learn/core/network/api_error_message.dart';
import 'package:claude_code_learn/core/network/api_error_type.dart';
import 'package:claude_code_learn/core/network/api_exception.dart';
import 'package:claude_code_learn/core/validators/profile_validators.dart';

/// プロフィール（名前）編集画面。
class ProfileEditScreen extends HookConsumerWidget {
  const ProfileEditScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 編集開始時点の名前で初期化する（以降の認証状態の変化で入力内容を上書きしない）。
    final initialName = useMemoized(
      () => ref.read(authControllerProvider).value?.name ?? '',
    );
    final formKey = useMemoized(() => GlobalKey<FormState>());
    final nameController = useTextEditingController(text: initialName);
    // サーバーのバリデーションエラー（400 の detail.name）。入力が変わったら消す。
    final serverNameError = useState<String?>(null);
    final name = useValueListenable(nameController);
    useEffect(() {
      serverNameError.value = null;
      return null;
    }, [name.text]);

    final saveAsync = ref.watch(profileEditControllerProvider);
    final isSaving = saveAsync.isLoading;
    // 変更がないとき・保存中は保存ボタンを無効化する。
    final canSubmit = !isSaving && name.text.trim() != initialName;

    ref.listen<AsyncValue<void>>(profileEditControllerProvider, (prev, next) {
      if (prev is! AsyncLoading) return;
      next.whenOrNull(
        data: (_) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('名前を変更しました')),
          );
          context.pop();
        },
        error: (e, _) {
          final fieldError = _nameFieldError(e);
          if (fieldError != null) {
            serverNameError.value = fieldError;
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(apiErrorMessage(e))),
            );
          }
        },
      );
    });

    void submit() {
      if (!canSubmit) return;
      FocusScope.of(context).unfocus();
      if (!formKey.currentState!.validate()) return;
      ref.read(profileEditControllerProvider.notifier).save(nameController.text);
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('名前を編集'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 16),
              TextFormField(
                controller: nameController,
                autofocus: true,
                enabled: !isSaving,
                keyboardType: TextInputType.name,
                textInputAction: TextInputAction.done,
                decoration: const InputDecoration(labelText: '名前'),
                validator: profileValidators.name,
                forceErrorText: serverNameError.value,
                onFieldSubmitted: (_) => submit(),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: canSubmit ? submit : null,
                child: isSaving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('保存'),
              ),
              TextButton(
                onPressed: isSaving ? null : () => context.pop(),
                child: const Text('キャンセル'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// 400 VALIDATION_ERROR の `detail.name` を取り出す。該当しなければ null。
  static String? _nameFieldError(Object error) => switch (error) {
        ServerApiException(
          errorType: ApiErrorType.validationError,
          :final fieldErrors,
        ) =>
          fieldErrors?['name'],
        _ => null,
      };
}
