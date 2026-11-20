import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:claude_code_learn/core/network/dio_client.dart';
import 'package:claude_code_learn/dto/requests/refresh_request.dart';
import 'package:claude_code_learn/dto/responses/login_response.dart';

part 'refresh_api_client.g.dart';

/// トークンリフレッシュ専用の API。
///
/// [AuthInterceptor] を通らない Dio で送る。refresh 自身の 401 を
/// AuthInterceptor が再び refresh しようとして再帰・デッドロックするのを防ぐため。
@RestApi()
abstract class RefreshApiClient {
  factory RefreshApiClient(Dio dio, {String baseUrl}) = _RefreshApiClient;

  @POST('/auth/refresh')
  Future<LoginResponse> refresh(@Body() RefreshRequest req);
}

@Riverpod(keepAlive: true)
RefreshApiClient refreshApiClient(Ref ref) =>
    RefreshApiClient(ref.watch(refreshDioClientProvider));
