import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:claude_code_learn/controllers/auth_controller.dart';
import 'package:claude_code_learn/services/token_refresh_service.dart';
import 'package:claude_code_learn/services/token_storage.dart';

/// 認証が必要なエンドポイントに Bearer トークンを注入し、
/// 401（アクセストークン期限切れ）時はトークンをリフレッシュして 1 回だけ再送するインターセプタ。
///
/// - refresh できない（リフレッシュトークン無効・未保存、再送も 401）→ セッション切れ処理
/// - refresh が 401 以外で失敗（通信エラー・429・5xx 等）→ セッションを残し、元のエラーを返す
class AuthInterceptor extends Interceptor {
  AuthInterceptor(this._ref, this._dio);

  final Ref _ref;

  /// 再送に使う Dio（このインターセプタ自身を含むメインの Dio）。
  final Dio _dio;

  /// 認証不要・Bearer 注入対象外のパス（末尾一致）。
  static const _authFreePaths = ['/auth/login', '/auth/register', '/auth/refresh'];

  /// 再送済みリクエストの印。再送も 401 なら refresh を繰り返さない。
  static const _retriedKey = 'authInterceptor.retried';

  bool _isAuthFree(String path) => _authFreePaths.any(path.endsWith);

  TokenStorage get _storage => _ref.read(tokenStorageProvider);

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (!_isAuthFree(options.path)) {
      final token = await _storage.readAccessToken();
      if (token != null) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final options = err.requestOptions;
    // ログイン/登録の 401（資格情報誤り）は refresh・強制ログアウトの対象にしない。
    if (err.response?.statusCode != 401 || _isAuthFree(options.path)) {
      return handler.next(err);
    }
    if (options.extra[_retriedKey] == true) {
      _expireSession();
      return handler.next(err);
    }

    final String accessToken;
    try {
      accessToken = await _freshAccessToken(options);
    } on RefreshTokenInvalidException {
      _expireSession();
      return handler.next(err);
    } on Object {
      return handler.next(err);
    }

    try {
      final response = await _dio.fetch<dynamic>(
        options.copyWith(
          headers: {...options.headers, 'Authorization': 'Bearer $accessToken'},
          extra: {...options.extra, _retriedKey: true},
        ),
      );
      handler.resolve(response);
    } on DioException catch (e) {
      handler.next(e);
    }
  }

  /// 失敗したリクエストより新しいアクセストークンが既に保存されていればそれを使う
  /// （並行リクエストの refresh が先に完了した場合）。なければ refresh する。
  Future<String> _freshAccessToken(RequestOptions failed) async {
    final current = await _storage.readAccessToken();
    if (current != null && failed.headers['Authorization'] != 'Bearer $current') {
      return current;
    }
    return _ref.read(tokenRefreshServiceProvider).refresh();
  }

  void _expireSession() {
    // 循環初期化を避けるため実行時に lazy read する。
    _ref.read(authControllerProvider.notifier).handleUnauthorized();
  }
}
