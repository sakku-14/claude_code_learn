import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:claude_code_learn/core/network/api_exception.dart';
import 'package:claude_code_learn/dto/requests/login_request.dart';
import 'package:claude_code_learn/dto/requests/sign_up_request.dart';
import 'package:claude_code_learn/dto/requests/update_profile_request.dart';
import 'package:claude_code_learn/models/user.dart';
import 'package:claude_code_learn/services/auth_service.dart';
import 'package:claude_code_learn/services/token_storage.dart';

import '../helpers/fake_api_client.dart';

void main() {
  late FakeApiClient api;
  late TokenStorage storage;
  late AuthService service;

  const user = User(id: 1, name: '山田太郎', email: 'taro@example.com');

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    api = FakeApiClient();
    storage = const TokenStorage(FlutterSecureStorage());
    service = AuthService(api, storage);
  });

  group('login', () {
    test('成功したとき、アクセストークンとリフレッシュトークンの両方を保存しユーザーを返す (AC-1)', () async {
      final result = await service.login(
        const LoginRequest(email: 'taro@example.com', password: 'password123'),
      );

      expect(result, user);
      expect(await storage.readAccessToken(), 'access-1');
      expect(await storage.readRefreshToken(), 'refresh-1');
    });
  });

  group('signUp', () {
    test('成功したとき、アクセストークンとリフレッシュトークンの両方を保存しユーザーを返す (AC-2)', () async {
      final result = await service.signUp(
        const SignUpRequest(
          name: '山田太郎',
          email: 'taro@example.com',
          password: 'password123',
        ),
      );

      expect(result, user);
      expect(await storage.readAccessToken(), 'access-1');
      expect(await storage.readRefreshToken(), 'refresh-1');
    });
  });

  group('logout', () {
    test('API が失敗しても両トークンが破棄される (AC-10)', () async {
      await storage.saveTokens(accessToken: 'a', refreshToken: 'r');
      api.logoutError = DioException(
        requestOptions: RequestOptions(path: '/auth/logout'),
        error: const ApiException.network(),
      );

      await expectLater(service.logout(), throwsA(isA<ApiException>()));

      expect(await storage.readAccessToken(), isNull);
      expect(await storage.readRefreshToken(), isNull);
    });
  });

  group('deleteAccount', () {
    test('API が失敗しても両トークンが破棄される (AC-11)', () async {
      await storage.saveTokens(accessToken: 'a', refreshToken: 'r');
      api.deleteMeError = DioException(
        requestOptions: RequestOptions(path: '/users/me'),
        error: const ApiException.network(),
      );

      await expectLater(service.deleteAccount(), throwsA(isA<ApiException>()));

      expect(await storage.readAccessToken(), isNull);
      expect(await storage.readRefreshToken(), isNull);
    });
  });

  group('updateProfile', () {
    test('PATCH /users/me のレスポンスをドメインモデルに変換して返す', () async {
      final result = await service.updateProfile(
        const UpdateProfileRequest(name: '新しい名前'),
      );

      expect(api.lastUpdateMeRequest?.name, '新しい名前');
      expect(result, user.copyWith(name: '新しい名前'));
    });

    test('DioException に包まれた ApiException をそのまま投げる', () async {
      const error = ApiException.network();
      api.updateMeError = DioException(
        requestOptions: RequestOptions(path: '/users/me'),
        error: error,
      );

      await expectLater(
        service.updateProfile(const UpdateProfileRequest(name: 'x')),
        throwsA(error),
      );
    });
  });
}
