import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:claude_code_learn/models/user.dart';
import 'package:claude_code_learn/repositories/auth_repository.dart';
import 'package:claude_code_learn/services/auth_service.dart';
import 'package:claude_code_learn/services/token_storage.dart';

import '../helpers/fake_api_client.dart';

class SpyAuthService extends AuthService {
  SpyAuthService(TokenStorage storage) : super(FakeApiClient(), storage);

  int getMeCalls = 0;

  @override
  Future<User> getMe() {
    getMeCalls++;
    return super.getMe();
  }
}

void main() {
  late TokenStorage storage;
  late SpyAuthService service;
  late AuthRepository repository;

  void init(Map<String, String> stored) {
    FlutterSecureStorage.setMockInitialValues(stored);
    storage = const TokenStorage(FlutterSecureStorage());
    service = SpyAuthService(storage);
    repository = AuthRepository(service, storage);
  }

  group('restoreSession', () {
    test('トークンが何も保存されていないとき、API を呼ばず null を返す', () async {
      init({});

      expect(await repository.restoreSession(), isNull);
      expect(service.getMeCalls, 0);
    });

    test('両トークンが保存されているとき、GET /users/me でユーザーを復元する (AC-8)', () async {
      init({'auth_token': 'a', 'refresh_token': 'r'});

      expect(await repository.restoreSession(), isA<User>());
      expect(service.getMeCalls, 1);
    });

    test('リフレッシュトークンだけが保存されているとき、GET /users/me を試みる（401 なら refresh で復元される） (AC-8)', () async {
      init({'refresh_token': 'r'});

      expect(await repository.restoreSession(), isA<User>());
      expect(service.getMeCalls, 1);
    });
  });
}
