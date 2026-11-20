import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:claude_code_learn/core/network/api_log_interceptor.dart';

import '../../helpers/fake_http_adapter.dart';

void main() {
  late List<String> logs;
  late Dio dio;
  late FakeHttpAdapter adapter;

  setUp(() {
    logs = [];
    adapter = FakeHttpAdapter((_) async => const FakeResponse(200, {'id': 1, 'name': '山田太郎'}));
    dio = Dio(BaseOptions(baseUrl: 'http://api.test', headers: {'Api-Version': '1'}))
      ..httpClientAdapter = adapter
      ..interceptors.add(ApiLogInterceptor(log: logs.add));
  });

  test('1 回の通信で、リクエストとレスポンスがそれぞれ 1 件のログにまとまる', () async {
    await dio.post<Object>('/auth/login', data: {'email': 'taro@example.com'});

    expect(logs, hasLength(2));
  });

  test('リクエストのログに、メソッド・URL・ヘッダ・ボディが含まれる', () async {
    await dio.post<Object>('/auth/login', data: {'email': 'taro@example.com'});

    final request = logs.first;
    expect(request, contains('POST http://api.test/auth/login'));
    expect(request, contains('Api-Version: 1'));
    expect(request, contains('"email": "taro@example.com"'));
  });

  test('レスポンスのログに、ステータス・メソッド・URL・ボディが含まれる', () async {
    await dio.post<Object>('/auth/login', data: {'email': 'taro@example.com'});

    final response = logs.last;
    expect(response, contains('200 POST http://api.test/auth/login'));
    expect(response, contains('"name": "山田太郎"'));
  });

  test('エラーレスポンスのときも、ステータスとボディを 1 件のログにまとめる', () async {
    adapter.handler = (_) async => const FakeResponse(401, unauthorizedJson);

    await expectLater(dio.get<Object>('/users/me'), throwsA(isA<DioException>()));

    expect(logs, hasLength(2));
    expect(logs.last, contains('401 GET http://api.test/users/me'));
    expect(logs.last, contains('"code": "UNAUTHORIZED"'));
  });

  test('通信エラーでレスポンスがないときも、エラー内容を 1 件のログにまとめる', () async {
    adapter.handler = (_) async => const FakeResponse.connectionError();

    await expectLater(dio.get<Object>('/users/me'), throwsA(isA<DioException>()));

    expect(logs, hasLength(2));
    expect(logs.last, contains('GET http://api.test/users/me'));
    expect(logs.last, contains('connectionError'));
  });
}
