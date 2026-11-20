import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:claude_code_learn/controllers/auth_controller.dart';
import 'package:claude_code_learn/dto/requests/update_profile_request.dart';
import 'package:claude_code_learn/repositories/auth_repository.dart';

part 'profile_edit_controller.g.dart';

/// プロフィール編集画面の保存処理の状態（送信中 / 成功 / 失敗）を持つ。
/// ユーザー情報そのものは [AuthController] が持ち、保存成功時に更新する。
@riverpod
class ProfileEditController extends _$ProfileEditController {
  @override
  FutureOr<void> build() {}

  /// 前後の空白を除去した名前で保存する。
  Future<void> save(String name) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final user = await ref.read(authRepositoryProvider).updateProfile(
            UpdateProfileRequest(name: name.trim()),
          );
      ref.read(authControllerProvider.notifier).updateUser(user);
    });
  }
}
