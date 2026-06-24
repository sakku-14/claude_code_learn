import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:claude_code_learn/controllers/auth_controller.dart';
import 'package:claude_code_learn/services/token_storage.dart';

/// 認証が必要なエンドポイントに Bearer トークンを注入し、
/// 401（セッション切れ）を共通処理するインターセプタ。
class AuthInterceptor extends Interceptor {
  AuthInterceptor(this._ref);

  final Ref _ref;

  /// 認証不要・Bearer 注入対象外のパス（末尾一致）。
  static const _authFreePaths = ['/auth/login', '/auth/register'];

  bool _isAuthFree(String path) =>
      _authFreePaths.any(path.endsWith);

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (!_isAuthFree(options.path)) {
      final token = await _ref.read(tokenStorageProvider).read();
      if (token != null) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final isUnauthorized = err.response?.statusCode == 401;
    // ログイン/登録の 401（資格情報誤り）は強制ログアウト対象にしない。
    if (isUnauthorized && !_isAuthFree(err.requestOptions.path)) {
      // 循環初期化を避けるため実行時に lazy read する。
      _ref.read(authControllerProvider.notifier).handleUnauthorized();
    }
    handler.next(err);
  }
}
