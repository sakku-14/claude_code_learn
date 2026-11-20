import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'package:claude_code_learn/core/router/app_router.dart';
import 'package:claude_code_learn/models/user.dart';

void main() {
  const loggedIn = AsyncData<User?>(User(id: 1, name: '山田太郎', email: 'taro@example.com'));
  const loggedOut = AsyncData<User?>(null);
  const loading = AsyncLoading<User?>();

  group('authRedirect', () {
    for (final location in ['/tab1', '/tab4', '/profile', '/posts/1']) {
      test('未ログインで認証必須の $location にいるとき、/login へリダイレクトする (AC-5)', () {
        expect(authRedirect(location, loggedOut), '/login');
      });
    }

    for (final location in ['/login', '/signup', '/splash']) {
      test('未ログインで $location にいるとき、リダイレクトしない', () {
        expect(authRedirect(location, loggedOut), isNull);
      });
    }

    test('ログイン済みのとき、リダイレクトしない', () {
      expect(authRedirect('/tab1', loggedIn), isNull);
      expect(authRedirect('/login', loggedIn), isNull);
    });

    test('認証状態がローディング中のとき、リダイレクトしない', () {
      expect(authRedirect('/profile', loading), isNull);
    });

    test('ログイン失敗などでエラー状態のとき、ログイン画面ではリダイレクトしない', () {
      final error = AsyncError<User?>(Exception('login failed'), StackTrace.empty);
      expect(authRedirect('/login', error), isNull);
    });
  });

  group('isLoggedOut', () {
    test('AsyncData(null) のときだけ true（refresh のきっかけはこの値の変化だけ）', () {
      expect(isLoggedOut(loggedOut), isTrue);
      expect(isLoggedOut(loggedIn), isFalse);
      expect(isLoggedOut(loading), isFalse);
      expect(
        isLoggedOut(AsyncError<User?>(Exception('x'), StackTrace.empty)),
        isFalse,
      );
    });

    test('名前だけが変わったユーザー同士では判定が変わらない（refresh されない）', () {
      const renamed = AsyncData<User?>(
        User(id: 1, name: '新しい名前', email: 'taro@example.com'),
      );
      expect(isLoggedOut(loggedIn), isLoggedOut(renamed));
    });
  });
}
