import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'package:claude_code_learn/app.dart';
import 'package:claude_code_learn/controllers/auth_controller.dart';
import 'package:claude_code_learn/dto/requests/login_request.dart';
import 'package:claude_code_learn/dto/requests/update_profile_request.dart';
import 'package:claude_code_learn/models/user.dart';
import 'package:claude_code_learn/repositories/auth_repository.dart';
import 'package:claude_code_learn/views/auth/login_screen.dart';
import 'package:claude_code_learn/views/profile/profile_edit_screen.dart';
import 'package:claude_code_learn/views/profile/profile_screen.dart';
import 'package:claude_code_learn/views/tab1/tab1_screen.dart';
import 'package:claude_code_learn/views/tab4/tab4_screen.dart';

const _user = User(id: 1, name: '山田太郎', email: 'taro@example.com');

class _FakeAuthRepository extends Fake implements AuthRepository {
  @override
  Future<User?> restoreSession() async => _user;

  @override
  Future<User> login(LoginRequest req) async => _user;

  @override
  Future<User> updateProfile(UpdateProfileRequest req) async {
    await Future<void>.delayed(const Duration(milliseconds: 50));
    return _user.copyWith(name: req.name);
  }

  @override
  Future<void> logout() async {}

  @override
  Future<void> deleteAccount() async {}

  @override
  Future<void> clearSession() async {}
}

/// 本物の App（GoRouter の redirect / refreshListenable 込み）で動かす。
void main() {
  late ProviderContainer container;

  Future<void> openEditScreen(WidgetTester tester) async {
    container = ProviderContainer(
      overrides: [
        authRepositoryProvider.overrideWithValue(_FakeAuthRepository()),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const App()),
    );
    // スプラッシュ → Tab1
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tab 4'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'プロフィール'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('山田太郎'));
    await tester.pumpAndSettle();
    expect(find.byType(ProfileEditScreen), findsOneWidget);
  }

  Future<void> save(WidgetTester tester, String name) async {
    await tester.enterText(find.byType(TextFormField), name);
    await tester.pump();
    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle();
  }

  testWidgets('保存に成功したらプロフィール画面に戻り、新しい名前が表示される', (tester) async {
    await openEditScreen(tester);

    await save(tester, '新しい名前');

    expect(find.byType(ProfileEditScreen), findsNothing);
    expect(find.byType(ProfileScreen), findsOneWidget);
    expect(find.text('新しい名前'), findsOneWidget);

    // 画面スタックが壊れていない: もう一度戻ると Tab4 に戻る
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(Tab4Screen), findsOneWidget);
  });

  testWidgets('続けて 2 回編集しても、毎回プロフィール画面に戻る', (tester) async {
    await openEditScreen(tester);
    await save(tester, '一回目');
    expect(find.byType(ProfileEditScreen), findsNothing);

    await tester.tap(find.text('一回目'));
    await tester.pumpAndSettle();
    await save(tester, '二回目');

    expect(find.byType(ProfileEditScreen), findsNothing);
    expect(find.text('二回目'), findsOneWidget);
  });

  testWidgets('名前変更後にログアウトすると、ログイン画面へリダイレクトされる', (tester) async {
    await openEditScreen(tester);
    await save(tester, '新しい名前');

    await tester.tap(find.widgetWithText(FilledButton, 'ログアウト'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'ログアウト'));
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('退会すると、ログイン画面へリダイレクトされる', (tester) async {
    await openEditScreen(tester);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(OutlinedButton, '退会する'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, '退会する'));
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('編集画面を開いたままセッション切れになると、ログイン画面へリダイレクトされる', (tester) async {
    await openEditScreen(tester);

    container.read(authControllerProvider.notifier).handleUnauthorized();
    await tester.pumpAndSettle();

    expect(find.byType(ProfileEditScreen), findsNothing);
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('ログアウト後に再ログインすると Tab1 に遷移する', (tester) async {
    await openEditScreen(tester);
    container.read(authControllerProvider.notifier).handleUnauthorized();
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);

    await container.read(authControllerProvider.notifier).login('a@b.cc', 'password123');
    await tester.pumpAndSettle();

    expect(find.byType(Tab1Screen), findsOneWidget);
  });
}
