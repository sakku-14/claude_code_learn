import 'package:dio/dio.dart';

import 'package:claude_code_learn/core/logging/app_logger.dart';
import 'package:claude_code_learn/core/network/api_error_type.dart';
import 'package:claude_code_learn/core/network/api_exception.dart';

class ApiErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final apiException = _convert(err);
    appLogger.e(
      'API error: ${err.requestOptions.method} ${err.requestOptions.uri}',
      error: apiException,
      stackTrace: err.stackTrace,
    );
    handler.reject(
      DioException(
        requestOptions: err.requestOptions,
        response: err.response,
        type: err.type,
        error: apiException,
        stackTrace: err.stackTrace,
      ),
    );
  }

  ApiException _convert(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionError:
        return const ApiException.network();
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const ApiException.timeout();
      default:
        final status = e.response?.statusCode ?? 0;
        final data = e.response?.data;

        ApiErrorType errorType = ApiErrorType.unknown;
        String? message;
        Map<String, String>? fieldErrors;

        if (data is Map) {
          errorType = ApiErrorType.fromCode(data['code'] as String?);
          final detail = data['detail'];
          if (detail is Map) {
            if (detail.containsKey('message')) {
              message = detail['message']?.toString();
            } else {
              // フィールドマップ形（VALIDATION_ERROR / CONFLICT 等）
              fieldErrors = detail.map(
                (key, value) => MapEntry('$key', '$value'),
              );
            }
          }
        }

        return ApiException.server(
          statusCode: status,
          errorType: errorType,
          message: message,
          fieldErrors: fieldErrors,
        );
    }
  }
}
