import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:claude_code_learn/core/constants/app_constants.dart';
import 'package:claude_code_learn/core/logging/app_logger.dart';
import 'package:claude_code_learn/core/network/api_client.dart';
import 'package:claude_code_learn/core/network/api_error_interceptor.dart';
import 'package:claude_code_learn/core/network/auth_interceptor.dart';

part 'dio_client.g.dart';

/// メイン / refresh 用 Dio で共通の設定。`Api-Version` は全エンドポイントで必須。
BaseOptions _baseOptions() => BaseOptions(
      baseUrl: AppConstants.apiBaseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      responseType: ResponseType.json,
      headers: {
        'Content-Type': 'application/json',
        'Api-Version': AppConstants.apiVersion,
      },
    );

LogInterceptor _logInterceptor() => LogInterceptor(
      requestBody: true,
      responseBody: true,
      logPrint: (obj) => appLogger.d(obj),
    );

@Riverpod(keepAlive: true)
Dio dioClient(Ref ref) {
  final dio = Dio(_baseOptions());
  return dio
    ..interceptors.addAll([
      AuthInterceptor(ref, dio),
      ApiErrorInterceptor(),
      _logInterceptor(),
    ]);
}

@Riverpod(keepAlive: true)
Dio refreshDioClient(Ref ref) {
  return Dio(_baseOptions())
    ..interceptors.addAll([ApiErrorInterceptor(), _logInterceptor()]);
}

@Riverpod(keepAlive: true)
ApiClient apiClient(Ref ref) => ApiClient(ref.watch(dioClientProvider));
