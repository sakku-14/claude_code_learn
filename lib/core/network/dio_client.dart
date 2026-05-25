import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:claude_code_learn/core/constants/app_constants.dart';
import 'package:claude_code_learn/core/network/api_client.dart';
import 'package:claude_code_learn/core/network/api_error_interceptor.dart';

part 'dio_client.g.dart';

@Riverpod(keepAlive: true)
Dio dioClient(Ref ref) {
  return Dio(
      BaseOptions(
        baseUrl: AppConstants.apiBaseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        responseType: ResponseType.json,
        headers: {'Content-Type': 'application/json'},
      ),
    )
    ..interceptors.addAll([
      ApiErrorInterceptor(),
      LogInterceptor(requestBody: true, responseBody: true),
    ]);
  // )..interceptors.add(ApiErrorInterceptor());
}

@Riverpod(keepAlive: true)
ApiClient apiClient(Ref ref) => ApiClient(ref.watch(dioClientProvider));
