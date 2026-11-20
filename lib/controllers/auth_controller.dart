import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:claude_code_learn/controllers/session_expired_controller.dart';
import 'package:claude_code_learn/core/logging/app_logger.dart';
import 'package:claude_code_learn/dto/requests/login_request.dart';
import 'package:claude_code_learn/dto/requests/sign_up_request.dart';
import 'package:claude_code_learn/models/user.dart';
import 'package:claude_code_learn/repositories/auth_repository.dart';

part 'auth_controller.g.dart';

@Riverpod(keepAlive: true)
class AuthController extends _$AuthController {
  /// セッション復元・ログアウト・退会の処理中は true。
  /// この間に [handleUnauthorized] が呼ばれても、処理側が最終状態を決めるため
  /// 状態変更とセッション切れ通知を行わない。
  bool _sessionTransition = false;

  @override
  Future<User?> build() async {
    // 起動時にトークンからセッションを復元（自動ログイン）。
    // 復元失敗（トークン切れ等）は未ログイン扱いにしてアプリ起動をブロックしない。
    _sessionTransition = true;
    try {
      return await ref.read(authRepositoryProvider).restoreSession();
    } on Object {
      await ref.read(authRepositoryProvider).clearSession();
      return null;
    } finally {
      _sessionTransition = false;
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

  /// プロフィール更新などで得た最新のユーザー情報を反映する。
  /// ログイン中でなければ（更新中にログアウト・セッション切れになった等）何もしない。
  void updateUser(User user) {
    if (state.value == null) return;
    state = AsyncData(user);
  }

  /// API の成否にかかわらず未ログインにする（トークンは Service 層で破棄済み）。
  Future<void> logout() =>
      _endSession('Logout', () => ref.read(authRepositoryProvider).logout());

  /// API の成否にかかわらず未ログインにする（トークンは Service 層で破棄済み）。
  Future<void> deleteAccount() => _endSession(
        'Delete account',
        () => ref.read(authRepositoryProvider).deleteAccount(),
      );

  Future<void> _endSession(String label, Future<void> Function() body) async {
    state = const AsyncLoading();
    _sessionTransition = true;
    try {
      await body();
    } on Object catch (e, st) {
      appLogger.w('$label API failed', error: e, stackTrace: st);
    } finally {
      _sessionTransition = false;
      state = const AsyncData(null);
    }
  }

  /// リフレッシュできない 401（セッション切れ）の共通処理。
  /// トークンを破棄し未ログインへ戻し、ログイン画面向けにセッション切れを通知する。
  void handleUnauthorized() {
    ref.read(authRepositoryProvider).clearSession();
    // 既に未ログインなら（ログアウト後に遅れて届いた 401 等）通知しない。
    if (_sessionTransition || state.value == null) return;
    state = const AsyncData(null);
    ref.read(sessionExpiredControllerProvider.notifier).notify();
  }
}
