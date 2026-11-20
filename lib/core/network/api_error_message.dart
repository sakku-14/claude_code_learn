import 'package:claude_code_learn/core/network/api_error_type.dart';
import 'package:claude_code_learn/core/network/api_exception.dart';

/// `ApiException`（やその他の例外）をユーザー向けの日本語メッセージへ変換する。
///
/// SnackBar / `ApiErrorView` など UI 全体で共通利用する。
String apiErrorMessage(Object error) {
  if (error is! ApiException) return '予期せぬエラーが発生しました';
  return switch (error) {
    NetworkApiException() => 'ネットワーク接続を確認してください',
    TimeoutApiException() => '通信がタイムアウトしました',
    ServerApiException(
      :final statusCode,
      :final errorType,
      :final message,
      :final fieldErrors,
    ) =>
      _serverMessage(statusCode, errorType, message, fieldErrors),
    UnknownApiException() => '予期せぬエラーが発生しました',
  };
}

String _serverMessage(
  int statusCode,
  ApiErrorType errorType,
  String? message,
  Map<String, String>? fieldErrors,
) {
  // フィールドマップ形（バリデーション / メール重複など）は先頭メッセージを表示。
  if (errorType.hasFieldErrors &&
      fieldErrors != null &&
      fieldErrors.isNotEmpty) {
    return fieldErrors.values.first;
  }
  if (message != null && message.isNotEmpty) return message;

  return switch (errorType) {
    ApiErrorType.validationError => '入力内容を確認してください',
    ApiErrorType.unauthorized => '認証に失敗しました',
    ApiErrorType.notFound => 'データが見つかりませんでした',
    ApiErrorType.conflict => 'すでに登録されています',
    ApiErrorType.rateLimited => 'しばらく時間をおいてから再度お試しください',
    ApiErrorType.internalError => 'サーバーエラーが発生しました',
    ApiErrorType.unknown => 'エラーが発生しました（$statusCode）',
  };
}
