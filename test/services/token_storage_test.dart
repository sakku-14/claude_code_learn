import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:claude_code_learn/services/token_storage.dart';

void main() {
  late TokenStorage storage;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    storage = const TokenStorage(FlutterSecureStorage());
  });

  group('saveTokens', () {
    test('保存するとアクセストークンとリフレッシュトークンの両方を読み出せる', () async {
      await storage.saveTokens(
        accessToken: 'access-1',
        refreshToken: 'refresh-1',
      );

      expect(await storage.readAccessToken(), 'access-1');
      expect(await storage.readRefreshToken(), 'refresh-1');
    });

    test('再保存すると両トークンとも新しい値で上書きされる', () async {
      await storage.saveTokens(accessToken: 'a1', refreshToken: 'r1');
      await storage.saveTokens(accessToken: 'a2', refreshToken: 'r2');

      expect(await storage.readAccessToken(), 'a2');
      expect(await storage.readRefreshToken(), 'r2');
    });
  });

  group('read', () {
    test('未保存のとき両トークンとも null を返す', () async {
      expect(await storage.readAccessToken(), isNull);
      expect(await storage.readRefreshToken(), isNull);
    });

    test('旧バージョンでアクセストークンだけ保存されているとき、リフレッシュトークンは null', () async {
      FlutterSecureStorage.setMockInitialValues({'auth_token': 'legacy'});

      expect(await storage.readAccessToken(), 'legacy');
      expect(await storage.readRefreshToken(), isNull);
    });
  });

  group('clear', () {
    test('両トークンとも削除される', () async {
      await storage.saveTokens(accessToken: 'a1', refreshToken: 'r1');

      await storage.clear();

      expect(await storage.readAccessToken(), isNull);
      expect(await storage.readRefreshToken(), isNull);
    });
  });
}
