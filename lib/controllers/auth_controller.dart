import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:claude_code_learn/dto/requests/login_request.dart';
import 'package:claude_code_learn/dto/requests/sign_up_request.dart';
import 'package:claude_code_learn/models/user.dart';
import 'package:claude_code_learn/repositories/auth_repository.dart';

part 'auth_controller.g.dart';

@Riverpod(keepAlive: true)
class AuthController extends _$AuthController {
  @override
  Future<User?> build() async {
    // 起動時にトークンからセッションを復元（自動ログイン）。
    // 復元失敗（トークン切れ等）は未ログイン扱いにしてアプリ起動をブロックしない。
    try {
      return await ref.read(authRepositoryProvider).restoreSession();
    } on Object {
      await ref.read(authRepositoryProvider).clearSession();
      return null;
    }
  }

  Future<void> login(String email, String password) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard<User?>(
      () => ref.read(authRepositoryProvider).login(
            LoginRequest(email: email, password: password),
          ),
    );
  }

  Future<void> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard<User?>(
      () => ref.read(authRepositoryProvider).signUp(
            SignUpRequest(name: name, email: email, password: password),
          ),
    );
  }

  Future<void> logout() async {
    state = const AsyncLoading();
    await ref.read(authRepositoryProvider).logout();
    state = const AsyncData(null);
  }

  Future<void> deleteAccount() async {
    state = const AsyncLoading();
    await ref.read(authRepositoryProvider).deleteAccount();
    state = const AsyncData(null);
  }

  /// 401（セッション切れ）の共通処理。トークンを破棄し未ログインへ戻す。
  void handleUnauthorized() {
    ref.read(authRepositoryProvider).clearSession();
    state = const AsyncData(null);
  }
}
