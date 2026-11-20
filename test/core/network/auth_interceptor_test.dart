import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'package:claude_code_learn/controllers/auth_controller.dart';
import 'package:claude_code_learn/core/network/api_exception.dart';
import 'package:claude_code_learn/core/network/dio_client.dart';
import 'package:claude_code_learn/core/network/refresh_api_client.dart';
import 'package:claude_code_learn/models/user.dart';
import 'package:claude_code_learn/services/token_storage.dart';

import '../../helpers/fake_http_adapter.dart';
import '../../helpers/fake_refresh_api_client.dart';

class SpyAuthController extends AuthController {
  int unauthorizedCalls = 0;

  @override
  Future<User?> build() async =>
      const User(id: 1, name: '山田太郎', email: 'taro@example.com');

  @override
  void handleUnauthorized() => unauthorizedCalls++;
}

const _me = {'id': 1, 'name': '山田太郎', 'email': 'taro@example.com'};

void main() {
  late ProviderContainer container;
  late FakeRefreshApiClient refreshApi;
  late SpyAuthController auth;
  late TokenStorage storage;
  late Dio dio;
  late FakeHttpAdapter adapter;

  /// アクセストークン [valid] 付きのリクエストだけ 200、それ以外は 401 を返すサーバー。
  Future<FakeResponse> Function(RequestOptions) acceptOnly(String valid) =>
      (options) async => options.headers['Authorization'] == 'Bearer $valid'
          ? const FakeResponse(200, _me)
          : const FakeResponse(401, unauthorizedJson);

  setUp(() async {
    FlutterSecureStorage.setMockInitialValues({});
    storage = const TokenStorage(FlutterSecureStorage());
    await storage.saveTokens(accessToken: 'access-old', refreshToken: 'refresh-old');

    refreshApi = FakeRefreshApiClient();
    auth = SpyAuthController();
    container = ProviderContainer.test(
      overrides: [
        refreshApiClientProvider.overrideWithValue(refreshApi),
        authControllerProvider.overrideWith(() => auth),
      ],
    );
    await container.read(authControllerProvider.future);

    dio = container.read(dioClientProvider);
    adapter = FakeHttpAdapter(acceptOnly('access-new'));
    dio.httpClientAdapter = adapter;
  });

  Matcher isApiStatus(int status) => isA<DioException>().having(
        (e) => e.error,
        'error',
        isA<ServerApiException>().having((x) => x.statusCode, 'statusCode', status),
      );

  test('401 のとき、refresh して新しいアクセストークンで元のリクエストを再送し、成功を返す (AC-3)', () async {
    final res = await dio.get<Map<String, dynamic>>('/users/me');

    expect(res.statusCode, 200);
    expect(res.data, _me);
    expect(adapter.paths, ['/users/me', '/users/me']);
    expect(adapter.requests.first.headers['Authorization'], 'Bearer access-old');
    expect(adapter.requests.last.headers['Authorization'], 'Bearer access-new');
    expect(refreshApi.calls.single.refreshToken, 'refresh-old');
    expect(await storage.readAccessToken(), 'access-new');
    expect(await storage.readRefreshToken(), 'refresh-new');
    expect(auth.unauthorizedCalls, 0);
  });

  test('同時に複数のリクエストが 401 になっても refresh は 1 回で、全リクエストが再送されて成功する (AC-4)', () async {
    final results = await Future.wait([
      dio.get<Map<String, dynamic>>('/users/me'),
      dio.get<Map<String, dynamic>>('/users/me'),
      dio.get<Map<String, dynamic>>('/users/me'),
    ]);

    expect(results.map((r) => r.statusCode), everyElement(200));
    expect(refreshApi.calls, hasLength(1));
    expect(auth.unauthorizedCalls, 0);
  });

  test('古いトークンで送ったリクエストの 401 が、別リクエストの refresh 完了後に届いたときは、refresh せず保存済みの新トークンで再送する (AC-4)', () async {
    adapter.handler = (o) async {
      if (adapter.requests.length == 1) {
        // 送信中に、別リクエストの refresh が完了して新トークンが保存された状況。
        await storage.saveTokens(accessToken: 'access-new', refreshToken: 'refresh-new');
        return const FakeResponse(401, unauthorizedJson);
      }
      return acceptOnly('access-new')(o);
    };

    final res = await dio.get<Map<String, dynamic>>('/users/me');

    expect(res.statusCode, 200);
    expect(adapter.requests.first.headers['Authorization'], 'Bearer access-old');
    expect(adapter.requests.last.headers['Authorization'], 'Bearer access-new');
    expect(refreshApi.calls, isEmpty);
  });

  test('refresh が 401 のとき、セッション切れ処理を呼び、元のリクエストは 401 で失敗する (AC-5)', () async {
    refreshApi.onRefresh = (_) async => throw statusError(401);

    await expectLater(dio.get<Object>('/users/me'), throwsA(isApiStatus(401)));
    expect(auth.unauthorizedCalls, 1);
    expect(adapter.paths, ['/users/me']);
  });

  for (final (label, error) in [
    ('通信エラー', DioException.connectionError(requestOptions: RequestOptions(path: '/auth/refresh'), reason: 'offline')),
    ('429', statusError(429)),
    ('500', statusError(500)),
  ]) {
    test('refresh が $label で失敗したとき、セッション切れ処理を呼ばず、トークンを保持し、元のリクエストの 401 エラーを返す (AC-6)', () async {
      refreshApi.onRefresh = (_) async => throw error;

      await expectLater(dio.get<Object>('/users/me'), throwsA(isApiStatus(401)));
      expect(auth.unauthorizedCalls, 0);
      expect(await storage.readRefreshToken(), 'refresh-old');
    });
  }

  test('refresh 後の再送も 401 のとき、refresh を繰り返さずセッション切れ処理を呼ぶ (AC-7)', () async {
    adapter.handler = (_) async => const FakeResponse(401, unauthorizedJson);

    await expectLater(dio.get<Object>('/users/me'), throwsA(isApiStatus(401)));
    expect(refreshApi.calls, hasLength(1));
    expect(adapter.paths, ['/users/me', '/users/me']);
    expect(auth.unauthorizedCalls, 1);
  });

  for (final path in ['/auth/login', '/auth/register', '/auth/refresh']) {
    test('$path の 401 では refresh もセッション切れ処理も行わず、Bearer も付けない (AC-12)', () async {
      adapter.handler = (_) async => const FakeResponse(401, unauthorizedJson);

      await expectLater(dio.post<Object>(path, data: {}), throwsA(isApiStatus(401)));
      expect(refreshApi.calls, isEmpty);
      expect(auth.unauthorizedCalls, 0);
      expect(adapter.requests.single.headers.containsKey('Authorization'), isFalse);
    });
  }

  test('リフレッシュトークンが保存されていないとき、refresh API を呼ばずにセッション切れ処理を呼ぶ (AC-13)', () async {
    FlutterSecureStorage.setMockInitialValues({'auth_token': 'access-old'});

    await expectLater(dio.get<Object>('/users/me'), throwsA(isApiStatus(401)));
    expect(refreshApi.calls, isEmpty);
    expect(auth.unauthorizedCalls, 1);
  });

  test('401 以外のエラーでは refresh しない', () async {
    adapter.handler = (_) async => const FakeResponse(500, {
          'code': 'INTERNAL_ERROR',
          'detail': {'message': 'boom'},
        });

    await expectLater(dio.get<Object>('/users/me'), throwsA(isApiStatus(500)));
    expect(refreshApi.calls, isEmpty);
    expect(auth.unauthorizedCalls, 0);
  });
}
