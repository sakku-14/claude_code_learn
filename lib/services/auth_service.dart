import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:claude_code_learn/core/network/api_client.dart';
import 'package:claude_code_learn/core/network/api_exception.dart';
import 'package:claude_code_learn/core/network/dio_client.dart';
import 'package:claude_code_learn/dto/requests/login_request.dart';
import 'package:claude_code_learn/dto/requests/sign_up_request.dart';
import 'package:claude_code_learn/dto/requests/update_profile_request.dart';
import 'package:claude_code_learn/dto/responses/login_response.dart';
import 'package:claude_code_learn/dto/responses/user_response.dart';
import 'package:claude_code_learn/models/user.dart';
import 'package:claude_code_learn/services/token_storage.dart';

part 'auth_service.g.dart';

class AuthService {
  AuthService(this._api, this._tokenStorage);

  final ApiClient _api;
  final TokenStorage _tokenStorage;

  Future<User> login(LoginRequest req) async {
    return _guard(() async {
      final response = await _api.login(req);
      await _tokenStorage.saveTokens(
        accessToken: response.token,
        refreshToken: response.refreshToken,
      );
      return response.toDomain();
    });
  }

  Future<User> signUp(SignUpRequest req) async {
    return _guard(() async {
      final response = await _api.register(req);
      await _tokenStorage.saveTokens(
        accessToken: response.token,
        refreshToken: response.refreshToken,
      );
      return response.toDomain();
    });
  }

  /// セッション復元用。保存済みトークンで現在のユーザーを取得する。
  Future<User> getMe() async {
    return _guard(() async {
      final response = await _api.getMe();
      return response.toDomain();
    });
  }

  /// プロフィール（名前）を更新し、更新後のユーザーを返す。
  Future<User> updateProfile(UpdateProfileRequest req) async {
    return _guard(() async {
      final response = await _api.updateMe(req);
      return response.toDomain();
    });
  }

  Future<void> logout() async {
    return _guard(() async {
      try {
        await _api.logout();
      } finally {
        await _tokenStorage.clear();
      }
    });
  }

  Future<void> deleteAccount() async {
    return _guard(() async {
      try {
        await _api.deleteMe();
      } finally {
        await _tokenStorage.clear();
      }
    });
  }

  Future<T> _guard<T>(Future<T> Function() body) async {
    try {
      return await body();
    } on DioException catch (e) {
      throw (e.error is ApiException)
          ? e.error as ApiException
          : ApiException.unknown(cause: e);
    }
  }
}

@Riverpod(keepAlive: true)
AuthService authService(Ref ref) => AuthService(
      ref.watch(apiClientProvider),
      ref.watch(tokenStorageProvider),
    );
