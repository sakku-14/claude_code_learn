enum ApiErrorType {
  notFound('NOT_FOUND'),
  unknown('UNKNOWN');

  final String code;
  const ApiErrorType(this.code);

  static ApiErrorType fromCode(String? code) =>
      values.firstWhere((e) => e.code == code, orElse: () => unknown);
}
