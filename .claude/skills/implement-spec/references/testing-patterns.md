# Unit テストパターン集

このプロジェクト（hooks_riverpod 3.x / freezed 3.x）での Unit テストの書き方。

## 目次

- 共通ルール（配置・命名・Fake）
- Riverpod: ProviderContainer.test
- パターン 1: Validator（純関数）
- パターン 2: Controller（Fake Repository を override）
- パターン 3: Service（Fake ApiClient でエラー変換を検証）
- パターン 4: Repository

## 共通ルール（配置・命名・Fake）

- テストは `test/` 配下に `lib/` とミラー構成で置く:
  `lib/controllers/auth_controller.dart` → `test/controllers/auth_controller_test.dart`
- `group()` は対象メソッド単位、`test()` 名は日本語で「〜のとき〜になる」と書く
- モックライブラリは使わず **手書きの Fake クラス**（`implements` で作る）を使う。
  依存が増えず、コード生成も不要なため。振る舞いが複雑になってきたら mocktail の導入をユーザーに相談する
- Fake はテストファイル内、複数ファイルで共有するなら `test/helpers/` に置く

## Riverpod: ProviderContainer.test

Riverpod 3.x では `ProviderContainer.test()` を使う（teardown で自動 dispose される）:

```dart
final container = ProviderContainer.test(
  overrides: [
    authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
  ],
);
```

## パターン 1: Validator（純関数）

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:claude_code_learn/core/validators/auth_validators.dart';

void main() {
  group('validateEmail', () {
    test('正しい形式のとき null を返す', () {
      expect(validateEmail('user@example.com'), isNull);
    });

    test('空のときエラーメッセージを返す', () {
      expect(validateEmail(''), isNotNull);
    });

    test('@ がないときエラーメッセージを返す', () {
      expect(validateEmail('invalid'), isNotNull);
    });
  });
}
```

観点: 正常系 / 空・null / 形式不正 / 境界値（最小・最大長）。

## パターン 2: Controller（Fake Repository を override）

Controller は Repository を Fake に差し替え、**状態遷移（AsyncValue の変化）** を検証する。

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:claude_code_learn/controllers/auth_controller.dart';
import 'package:claude_code_learn/models/user.dart';
import 'package:claude_code_learn/repositories/auth_repository.dart';

class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({this.shouldFail = false});
  final bool shouldFail;

  @override
  Future<User> login({required String email, required String password}) async {
    if (shouldFail) throw Exception('login failed');
    return const User(id: 1, name: 'テスト太郎', email: 'test@example.com');
  }

  // 実際の AuthRepository の公開メソッドに合わせて実装する
}

void main() {
  group('login', () {
    test('成功すると state が AsyncData(User) になる', () async {
      final container = ProviderContainer.test(
        overrides: [
          authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
        ],
      );

      await container
          .read(authControllerProvider.notifier)
          .login(email: 'test@example.com', password: 'password123');

      final state = container.read(authControllerProvider);
      expect(state.value, isNotNull);
      expect(state.value!.email, 'test@example.com');
    });

    test('失敗すると state が AsyncError になる', () async {
      final container = ProviderContainer.test(
        overrides: [
          authRepositoryProvider
              .overrideWithValue(FakeAuthRepository(shouldFail: true)),
        ],
      );

      await container
          .read(authControllerProvider.notifier)
          .login(email: 'test@example.com', password: 'wrong');

      expect(container.read(authControllerProvider).hasError, isTrue);
    });
  });
}
```

注意:

- Riverpod 3.x では `valueOrNull` は削除済み。`state.value`（`T?` を返す）を使う
- ローディング中の中間状態を検証したいときは `container.listen` で履歴を記録する
- Fake のメソッドシグネチャは必ず実クラスを Read して合わせる（推測で書かない）

## パターン 3: Service（Fake ApiClient でエラー変換を検証）

Service のテスト観点は 2 つ: **DTO → ドメインモデル変換（toDomain）** と **DioException → ApiException 変換**。

```dart
class FakeApiClient implements ApiClient {
  // 対象エンドポイントだけ実装し、他は noSuchMethod に任せてもよい
  @override
  Future<LoginResponse> login(LoginRequest req) async =>
      const LoginResponse(/* テスト用の値 */);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
```

```dart
test('レスポンスがドメインモデルに変換されて返る', () async {
  final service = AuthService(FakeApiClient());
  final user = await service.login(email: 'a@b.com', password: 'pass');
  expect(user, isA<User>()); // 戻り値が DTO でないことを担保
});

test('DioException が ApiException に変換されて throw される', () async {
  final service = AuthService(FakeThrowingApiClient());
  expect(
    () => service.login(email: 'a@b.com', password: 'pass'),
    throwsA(isA<ApiException>()),
  );
});
```

Service のコンストラクタが ApiClient を直接受け取らない場合は、実装を Read して
注入方法（provider override など）に合わせる。

## パターン 4: Repository

Service への単純な委譲だけならテスト省略可。キャッシュ・合成・分岐などの
ロジックがある場合のみ、Fake Service を注入して同様にテストする。
