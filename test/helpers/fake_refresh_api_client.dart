import 'package:dio/dio.dart';

import 'package:claude_code_learn/core/network/refresh_api_client.dart';
import 'package:claude_code_learn/dto/requests/refresh_request.dart';
import 'package:claude_code_learn/dto/responses/login_response.dart';

class FakeRefreshApiClient implements RefreshApiClient {
  final List<RefreshRequest> calls = [];

  /// 呼ばれるたびに結果を決める。既定は成功。
  Future<LoginResponse> Function(RefreshRequest req) onRefresh =
      (_) async => refreshedResponse;

  @override
  Future<LoginResponse> refresh(RefreshRequest req) {
    calls.add(req);
    return onRefresh(req);
  }
}

DioException statusError(int status) {
  final options = RequestOptions(path: '/auth/refresh');
  return DioException(
    requestOptions: options,
    response: Response(requestOptions: options, statusCode: status),
    type: DioExceptionType.badResponse,
  );
}

const refreshedResponse = LoginResponse(
  token: 'access-new',
  refreshToken: 'refresh-new',
  id: 1,
  name: '山田太郎',
  email: 'taro@example.com',
);
