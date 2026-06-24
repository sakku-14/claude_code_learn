import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:claude_code_learn/core/network/api_error_type.dart';

part 'api_exception.freezed.dart';

@freezed
sealed class ApiException with _$ApiException implements Exception {
  const factory ApiException.network() = NetworkApiException;
  const factory ApiException.timeout() = TimeoutApiException;
  const factory ApiException.server({
    required int statusCode,
    required ApiErrorType errorType,
    String? message,
    Map<String, String>? fieldErrors,
  }) = ServerApiException;
  const factory ApiException.unknown({Object? cause}) = UnknownApiException;
}
