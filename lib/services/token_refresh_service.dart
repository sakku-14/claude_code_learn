import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:claude_code_learn/core/logging/app_logger.dart';
import 'package:claude_code_learn/core/network/refresh_api_client.dart';
import 'package:claude_code_learn/dto/requests/refresh_request.dart';
import 'package:claude_code_learn/dto/responses/login_response.dart';
import 'package:claude_code_learn/services/token_storage.dart';

part 'token_refresh_service.g.dart';

/// リフレッシュトークンが無効（未保存・期限切れ・使用済み・別端末でのログイン）で、
/// セッションを継続できないことを表す。
class RefreshTokenInvalidException implements Exception {
  const RefreshTokenInvalidException();

  @override
  String toString() => 'RefreshTokenInvalidException';
}

class TokenRefreshService {
  TokenRefreshService(this._api, this._storage);

  final RefreshApiClient _api;
  final TokenStorage _storage;

  Future<String>? _inFlight;

  /// 保存済みリフレッシュトークンで新しいトークンを取得・保存し、新しいアクセストークンを返す。
  ///
  /// 実行中に再度呼ばれた場合は同じ Future を返す。サーバーはリフレッシュトークンを
  /// 使い捨てにする（ローテーション）ため、並行して送ると 2 回目以降が 401 になる。
  ///
  /// - リフレッシュトークンが無い / API が 401 → [RefreshTokenInvalidException]
  /// - それ以外の失敗（通信エラー・400・429・5xx 等）→ 元の例外をそのまま投げる
  Future<String> refresh() =>
      _inFlight ??= _refresh().whenComplete(() => _inFlight = null);

  Future<String> _refresh() async {
    final refreshToken = await _storage.readRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) {
      throw const RefreshTokenInvalidException();
    }

    final LoginResponse response;
    try {
      response = await _api.refresh(RefreshRequest(refreshToken: refreshToken));
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        throw const RefreshTokenInvalidException();
      }
      if (e.response?.statusCode == 400) {
        appLogger.e('Token refresh rejected as bad request', error: e);
      }
      rethrow;
    }

    await _storage.saveTokens(
      accessToken: response.token,
      refreshToken: response.refreshToken,
    );
    return response.token;
  }
}

@Riverpod(keepAlive: true)
TokenRefreshService tokenRefreshService(Ref ref) => TokenRefreshService(
      ref.watch(refreshApiClientProvider),
      ref.watch(tokenStorageProvider),
    );
