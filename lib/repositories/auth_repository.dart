import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:claude_code_learn/dto/requests/login_request.dart';
import 'package:claude_code_learn/dto/requests/sign_up_request.dart';
import 'package:claude_code_learn/dto/requests/update_profile_request.dart';
import 'package:claude_code_learn/models/user.dart';
import 'package:claude_code_learn/services/auth_service.dart';
import 'package:claude_code_learn/services/token_storage.dart';

part 'auth_repository.g.dart';

class AuthRepository {
  const AuthRepository(this._service, this._tokenStorage);

  final AuthService _service;
  final TokenStorage _tokenStorage;

  Future<User> login(LoginRequest req) => _service.login(req);

  Future<User> signUp(SignUpRequest req) => _service.signUp(req);

  Future<User> updateProfile(UpdateProfileRequest req) =>
      _service.updateProfile(req);

  Future<void> logout() => _service.logout();

  Future<void> deleteAccount() => _service.deleteAccount();

  /// 保存済みトークンがあれば `GET /users/me` でセッションを復元する。
  /// アクセストークンが期限切れ・未保存でも、リフレッシュトークンがあれば
  /// 401 → refresh → 再送で復元できるため、どちらかがあれば試みる。
  /// どちらも無い場合は未ログイン扱い（null）。
  Future<User?> restoreSession() async {
    final accessToken = await _tokenStorage.readAccessToken();
    final refreshToken = await _tokenStorage.readRefreshToken();
    if (accessToken == null && refreshToken == null) return null;
    return _service.getMe();
  }

  Future<void> clearSession() => _tokenStorage.clear();
}

@Riverpod(keepAlive: true)
AuthRepository authRepository(Ref ref) => AuthRepository(
      ref.watch(authServiceProvider),
      ref.watch(tokenStorageProvider),
    );
