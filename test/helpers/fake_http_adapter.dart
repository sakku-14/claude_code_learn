import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// 実際の通信を行わず、[handler] の返す内容をレスポンスにする Dio アダプタ。
/// 受け取ったリクエストは [requests] に記録する。
class FakeHttpAdapter implements HttpClientAdapter {
  FakeHttpAdapter(this.handler);

  Future<FakeResponse> Function(RequestOptions options) handler;

  final List<RequestOptions> requests = [];

  List<String> get paths => requests.map((r) => r.path).toList();

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final res = await handler(options);
    if (res.connectionError) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'fake connection error',
      );
    }
    return ResponseBody.fromString(
      res.body == null ? '' : jsonEncode(res.body),
      res.statusCode,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class FakeResponse {
  const FakeResponse(this.statusCode, [this.body]) : connectionError = false;

  const FakeResponse.connectionError()
      : statusCode = 0,
        body = null,
        connectionError = true;

  final int statusCode;
  final Object? body;
  final bool connectionError;
}

/// `/auth/refresh` 等が返す LoginResponse 形の JSON。
Map<String, Object> loginJson({
  String token = 'access-new',
  String refreshToken = 'refresh-new',
}) =>
    {
      'token': token,
      'refreshToken': refreshToken,
      'id': 1,
      'name': '山田太郎',
      'email': 'taro@example.com',
    };

const unauthorizedJson = {
  'code': 'UNAUTHORIZED',
  'detail': {'message': 'トークンが無効です'},
};
