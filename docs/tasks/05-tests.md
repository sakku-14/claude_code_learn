# タスク 05: テスト整備

validator の unit テスト、controller テスト、ログイン画面の widget テストの3スイートを雛形として整備する。他タスクと独立して実施可能。

## 前提(プロジェクト規約)

- コマンドは FVM 経由: `fvm flutter` / `fvm dart`
- import はすべて `package:claude_code_learn/...` 形式
- Riverpod 3.x(`AsyncValue.valueOrNull` は存在しない。`ProviderContainer` + `overrides` でテストする)

## 準備

```bash
fvm flutter pub add --dev mocktail
```

mocktail を選ぶ理由: コード生成不要(mockito の build_runner 追加負担がない)、null-safe、Riverpod のテスト例で標準的。

空の `test/widget_test.dart` は削除する。

## テスト対象の実装(参照用)

- `lib/core/validators/auth_validators.dart` — `authValidators.name/email/password/confirmPassword`。エラーメッセージ: `'名前を入力してください'` / `'メールアドレスを入力してください'` / `'メール形式が正しくありません'` / `'パスワードを入力してください'` / `'パスワードは8文字以上で入力してください'` / `'パスワード（確認）を入力してください'` / `'パスワードが一致しません'`
- `lib/controllers/post_controller.dart` — `postControllerProvider(id)` が `postRepositoryProvider` 経由で `fetchPost(id)` を呼ぶ
- `lib/controllers/auth_controller.dart` — `build()` で `authRepositoryProvider.restoreSession()` を呼ぶ。`login()` は `LoginRequest` を組み立てて `authRepositoryProvider.login(req)` を呼ぶ
- `lib/views/auth/login_screen.dart` — `authControllerProvider` を watch。ログイン成功時に `Tab1Route().go(context)` するため、**成功系のナビゲーション検証はルーター(`appRouterProvider`)が必要になりスコープ外**とする

## 作成するテスト(lib をミラーした配置)

### 1. `test/core/validators/auth_validators_test.dart`

純粋な unit テスト(`confirmPassword` が `TextEditingController` を取るため `flutter_test` を import)。

```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:claude_code_learn/core/validators/auth_validators.dart';

void main() {
  group('name', () {
    test('null・空文字はエラー', () {
      expect(authValidators.name(null), '名前を入力してください');
      expect(authValidators.name(''), '名前を入力してください');
    });

    test('入力ありは null', () {
      expect(authValidators.name('太郎'), isNull);
    });
  });

  group('email', () {
    test('空はエラー', () {
      expect(authValidators.email(''), 'メールアドレスを入力してください');
    });

    test('形式不正はエラー', () {
      expect(authValidators.email('foo'), 'メール形式が正しくありません');
      expect(authValidators.email('foo@bar'), 'メール形式が正しくありません');
    });

    test('正しい形式は null', () {
      expect(authValidators.email('foo@bar.com'), isNull);
    });
  });

  group('password', () {
    test('空はエラー', () {
      expect(authValidators.password(''), 'パスワードを入力してください');
    });

    test('8文字未満はエラー', () {
      expect(authValidators.password('1234567'), 'パスワードは8文字以上で入力してください');
    });

    test('8文字以上は null', () {
      expect(authValidators.password('12345678'), isNull);
    });
  });

  group('confirmPassword', () {
    late TextEditingController passwordController;

    setUp(() {
      passwordController = TextEditingController(text: 'password123');
    });

    tearDown(() {
      passwordController.dispose();
    });

    test('空はエラー', () {
      final validator = authValidators.confirmPassword(passwordController);
      expect(validator(''), 'パスワード（確認）を入力してください');
    });

    test('元のパスワードと不一致はエラー', () {
      final validator = authValidators.confirmPassword(passwordController);
      expect(validator('different1'), 'パスワードが一致しません');
    });

    test('一致すれば null', () {
      final validator = authValidators.confirmPassword(passwordController);
      expect(validator('password123'), isNull);
    });
  });
}
```

### 2. `test/controllers/post_controller_test.dart`

Repository を mock して Controller の状態遷移を検証する。

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:mocktail/mocktail.dart';

import 'package:claude_code_learn/controllers/post_controller.dart';
import 'package:claude_code_learn/models/post.dart';
import 'package:claude_code_learn/repositories/post_repository.dart';

class MockPostRepository extends Mock implements PostRepository {}

void main() {
  const post = Post(
    id: 1,
    title: 'title',
    body: 'body',
    tags: ['tag1'],
    reactions: PostReactions(likes: 10, dislikes: 2),
    views: 100,
    userId: 5,
  );

  late MockPostRepository repository;
  late ProviderContainer container;

  setUp(() {
    repository = MockPostRepository();
    container = ProviderContainer(
      overrides: [postRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);
  });

  test('取得成功で AsyncData になる', () async {
    when(() => repository.fetchPost(1)).thenAnswer((_) async => post);

    final result = await container.read(postControllerProvider(1).future);

    expect(result, post);
    expect(container.read(postControllerProvider(1)), const AsyncData(post));
    verify(() => repository.fetchPost(1)).called(1);
  });

  test('取得失敗で AsyncError になる', () async {
    when(() => repository.fetchPost(1)).thenThrow(Exception('network error'));

    await expectLater(
      container.read(postControllerProvider(1).future),
      throwsException,
    );
    expect(
      container.read(postControllerProvider(1)),
      isA<AsyncError<Post>>(),
    );
  });
}
```

### 3. `test/views/auth/login_screen_test.dart`

`authRepositoryProvider` を mock で override して LoginScreen を pump する。

ポイント:
- `AuthController.build()` が `restoreSession()` を呼ぶため、必ず `null` 返却をスタブする(未ログイン状態)
- 復元完了(AsyncLoading → AsyncData)を反映するため pump 後に追加の `pump()` が必要
- ログイン成功を返すと `Tab1Route().go(context)` が発火してルーターなしでは失敗するため、`login` は **完了しない Future** を返してボタン押下と呼び出しのみを検証する
- `verify(() => repository.login(any()))` には `LoginRequest` の fallback 登録が必要
- ログイン中は `CircularProgressIndicator` が回り続けるため `pumpAndSettle()` は使わない(タイムアウトする)

```dart
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:mocktail/mocktail.dart';

import 'package:claude_code_learn/dto/requests/login_request.dart';
import 'package:claude_code_learn/models/user.dart';
import 'package:claude_code_learn/repositories/auth_repository.dart';
import 'package:claude_code_learn/views/auth/login_screen.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository repository;

  setUpAll(() {
    registerFallbackValue(const LoginRequest(email: '', password: ''));
  });

  setUp(() {
    repository = MockAuthRepository();
    // AuthController.build() のセッション復元 → 未ログイン
    when(() => repository.restoreSession()).thenAnswer((_) async => null);
  });

  Future<void> pumpLoginScreen(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [authRepositoryProvider.overrideWithValue(repository)],
        child: const MaterialApp(home: LoginScreen()),
      ),
    );
    // restoreSession の完了（AsyncLoading → AsyncData(null)）を反映
    await tester.pump();
  }

  testWidgets('空入力でログインを押すとバリデーションエラーが表示される', (tester) async {
    await pumpLoginScreen(tester);

    await tester.tap(find.widgetWithText(FilledButton, 'ログイン'));
    await tester.pump();

    expect(find.text('メールアドレスを入力してください'), findsOneWidget);
    expect(find.text('パスワードを入力してください'), findsOneWidget);
    verifyNever(() => repository.login(any()));
  });

  testWidgets('メール形式が不正だとエラーが表示される', (tester) async {
    await pumpLoginScreen(tester);

    await tester.enterText(find.byType(TextFormField).first, 'foo');
    await tester.tap(find.widgetWithText(FilledButton, 'ログイン'));
    await tester.pump();

    expect(find.text('メール形式が正しくありません'), findsOneWidget);
    verifyNever(() => repository.login(any()));
  });

  testWidgets('正しい入力でログインを押すと login が1回呼ばれる', (tester) async {
    // 完了しない Future を返し、成功時のナビゲーション（Tab1Route().go）を発火させない
    when(() => repository.login(any()))
        .thenAnswer((_) => Completer<User>().future);

    await pumpLoginScreen(tester);

    await tester.enterText(find.byType(TextFormField).first, 'foo@bar.com');
    await tester.enterText(find.byType(TextFormField).last, 'password123');
    await tester.tap(find.widgetWithText(FilledButton, 'ログイン'));
    await tester.pump();

    verify(
      () => repository.login(
        const LoginRequest(email: 'foo@bar.com', password: 'password123'),
      ),
    ).called(1);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
}
```

補足: `LoginRequest` が const コンストラクタでない場合は `const` を外す。

## `CLAUDE.md` の更新

Commands セクションの単一テスト実行例を実在するパスに更新:

```bash
# Run a single test file
fvm flutter test test/core/validators/auth_validators_test.dart
```

## 完了条件・検証

1. `fvm flutter test` で3スイート全パス
2. `fvm flutter analyze` がエラーなし
3. `test/widget_test.dart` が削除されている
