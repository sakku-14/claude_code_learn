import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'package:claude_code_learn/core/network/api_error_type.dart';
import 'package:claude_code_learn/core/network/api_exception.dart';
import 'package:claude_code_learn/core/router/app_router.dart';
import 'package:claude_code_learn/dto/requests/update_profile_request.dart';
import 'package:claude_code_learn/models/user.dart';
import 'package:claude_code_learn/repositories/auth_repository.dart';
import 'package:claude_code_learn/views/profile/profile_edit_screen.dart';
import 'package:claude_code_learn/views/profile/profile_screen.dart';

const _user = User(id: 1, name: '山田太郎', email: 'taro@example.com');

class _FakeAuthRepository extends Fake implements AuthRepository {
  Object? updateError;

  @override
  Future<User?> restoreSession() async => _user;

  @override
  Future<User> updateProfile(UpdateProfileRequest req) async {
    await Future<void>.delayed(const Duration(milliseconds: 10));
    if (updateError != null) throw updateError!;
    return _user.copyWith(name: req.name);
  }
}

void main() {
  late _FakeAuthRepository repo;

  Future<void> openEditScreen(WidgetTester tester) async {
    final router = GoRouter(
      initialLocation: '/profile',
      routes: [$profileRoute],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [authRepositoryProvider.overrideWithValue(repo)],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('山田太郎'));
    await tester.pumpAndSettle();
    expect(find.byType(ProfileEditScreen), findsOneWidget);
  }

  setUp(() => repo = _FakeAuthRepository());

  testWidgets('保存に成功したら前の画面（プロフィール）に戻り、新しい名前が表示される', (tester) async {
    await openEditScreen(tester);

    await tester.enterText(find.byType(TextFormField), '  新しい名前  ');
    await tester.pump();
    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle();

    expect(find.byType(ProfileEditScreen), findsNothing);
    expect(find.byType(ProfileScreen), findsOneWidget);
    expect(find.text('新しい名前'), findsOneWidget);
    expect(find.text('名前を変更しました'), findsOneWidget);
  });

  testWidgets('400 のときは画面に留まり、detail.name を入力欄の下に表示する', (tester) async {
    repo.updateError = const ApiException.server(
      statusCode: 400,
      errorType: ApiErrorType.validationError,
      fieldErrors: {'name': 'サーバー側エラー'},
    );
    await openEditScreen(tester);

    await tester.enterText(find.byType(TextFormField), '新しい名前');
    await tester.pump();
    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle();

    expect(find.byType(ProfileEditScreen), findsOneWidget);
    expect(find.text('サーバー側エラー'), findsOneWidget);
  });
}
