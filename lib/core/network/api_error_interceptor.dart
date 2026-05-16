import 'package:dio/dio.dart';

import 'package:claude_code_learn/core/network/api_error_type.dart';
import 'package:claude_code_learn/core/network/api_exception.dart';

class ApiErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    handler.reject(
      DioException(
        requestOptions: err.requestOptions,
        response: err.response,
        type: err.type,
        error: _convert(err),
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
        String? errorTypeCode;
        String? message;
        if (data is Map) {
          errorTypeCode = data['errorType'] as String?;
          message = data['message'] as String?;
        }
        return ApiException.server(
          statusCode: status,
          errorType: ApiErrorType.fromCode(errorTypeCode),
          message: message,
        );
    }
  }
}
