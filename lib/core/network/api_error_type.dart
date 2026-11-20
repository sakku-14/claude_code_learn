/// バックエンドのエラー封筒 `{ code, detail }` の `code` に対応する型。
enum ApiErrorType {
  validationError('VALIDATION_ERROR'),
  unauthorized('UNAUTHORIZED'),
  notFound('NOT_FOUND'),
  conflict('CONFLICT'),
  rateLimited('RATE_LIMITED'),
  internalError('INTERNAL_ERROR'),
  unknown('UNKNOWN');

  final String code;
  const ApiErrorType(this.code);

  /// `detail` がフィールドマップ形（`{ "email": "..." }`）になる code かどうか。
  bool get hasFieldErrors =>
      this == validationError || this == conflict;

  static ApiErrorType fromCode(String? code) =>
      values.firstWhere((e) => e.code == code, orElse: () => unknown);
}
