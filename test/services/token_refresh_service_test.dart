import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:claude_code_learn/dto/responses/login_response.dart';
import 'package:claude_code_learn/services/token_refresh_service.dart';
import 'package:claude_code_learn/services/token_storage.dart';

import '../helpers/fake_refresh_api_client.dart';

void main() {
  late FakeRefreshApiClient api;
  late TokenStorage storage;
  late TokenRefreshService service;

  setUp(() async {
    FlutterSecureStorage.setMockInitialValues({});
    api = FakeRefreshApiClient();
    storage = const TokenStorage(FlutterSecureStorage());
    service = TokenRefreshService(api, storage);
    await storage.saveTokens(accessToken: 'access-old', refreshToken: 'refresh-old');
  });

  group('refresh', () {
    test('成功したとき、保存済みリフレッシュトークンで API を呼び、新しい両トークンを保存して新アクセストークンを返す (AC-3)', () async {
      final token = await service.refresh();

      expect(token, 'access-new');
      expect(api.calls.single.refreshToken, 'refresh-old');
      expect(await storage.readAccessToken(), 'access-new');
      expect(await storage.readRefreshToken(), 'refresh-new');
    });

    test('同時に複数回呼ばれても API 呼び出しは 1 回で、全員が同じ新トークンを受け取る (AC-4)', () async {
      final gate = Completer<void>();
      final original = api.onRefresh;
      api.onRefresh = (req) async {
        await gate.future;
        return original(req);
      };

      final futures = [service.refresh(), service.refresh(), service.refresh()];
      gate.complete();
      final tokens = await Future.wait(futures);

      expect(api.calls, hasLength(1));
      expect(tokens, everyElement('access-new'));
    });

    test('前回の refresh が完了した後に呼ばれたときは、新たに API を呼ぶ', () async {
      await service.refresh();
      await service.refresh();

      expect(api.calls, hasLength(2));
      expect(api.calls.last.refreshToken, 'refresh-new');
    });

    test('API が 401 を返したとき RefreshTokenInvalidException を投げ、トークンは書き換えない (AC-5)', () async {
      api.onRefresh = (_) async => throw statusError(401);

      await expectLater(
        service.refresh(),
        throwsA(isA<RefreshTokenInvalidException>()),
      );
      expect(await storage.readAccessToken(), 'access-old');
      expect(await storage.readRefreshToken(), 'refresh-old');
    });

    for (final status in [400, 429, 500]) {
      test('API が $status を返したとき、元の DioException をそのまま投げ、トークンを保持する (AC-6)', () async {
        final error = statusError(status);
        api.onRefresh = (_) async => throw error;

        await expectLater(service.refresh(), throwsA(same(error)));
        expect(await storage.readRefreshToken(), 'refresh-old');
      });
    }

    test('通信エラーのとき、元の DioException をそのまま投げ、トークンを保持する (AC-6)', () async {
      final error = DioException.connectionError(
        requestOptions: RequestOptions(path: '/auth/refresh'),
        reason: 'offline',
      );
      api.onRefresh = (_) async => throw error;

      await expectLater(service.refresh(), throwsA(same(error)));
      expect(await storage.readRefreshToken(), 'refresh-old');
    });

    test('リフレッシュトークンが保存されていないとき、API を呼ばずに RefreshTokenInvalidException を投げる (AC-13)', () async {
      FlutterSecureStorage.setMockInitialValues({'auth_token': 'legacy'});

      await expectLater(
        service.refresh(),
        throwsA(isA<RefreshTokenInvalidException>()),
      );
      expect(api.calls, isEmpty);
    });

    test('失敗した後に再度呼ばれたときは、新たに API を呼ぶ', () async {
      api.onRefresh = (_) async => throw statusError(500);
      await expectLater(service.refresh(), throwsA(isA<DioException>()));

      api.onRefresh = (_) async => const LoginResponse(
            token: 'access-new',
            refreshToken: 'refresh-new',
            id: 1,
            name: '山田太郎',
            email: 'taro@example.com',
          );
      expect(await service.refresh(), 'access-new');
      expect(api.calls, hasLength(2));
    });
  });
}
