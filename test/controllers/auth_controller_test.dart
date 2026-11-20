import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'package:claude_code_learn/controllers/auth_controller.dart';
import 'package:claude_code_learn/controllers/profile_edit_controller.dart';
import 'package:claude_code_learn/controllers/session_expired_controller.dart';
import 'package:claude_code_learn/core/network/api_error_type.dart';
import 'package:claude_code_learn/core/network/api_exception.dart';
import 'package:claude_code_learn/dto/requests/login_request.dart';
import 'package:claude_code_learn/dto/requests/sign_up_request.dart';
import 'package:claude_code_learn/dto/requests/update_profile_request.dart';
import 'package:claude_code_learn/models/user.dart';
import 'package:claude_code_learn/repositories/auth_repository.dart';

const _user = User(id: 1, name: '山田太郎', email: 'taro@example.com');

class FakeAuthRepository implements AuthRepository {
  /// restoreSession / logout / deleteAccount の途中で呼ばれる処理。
  /// AuthInterceptor が refresh 失敗時に handleUnauthorized を呼ぶ状況の再現に使う。
  void Function()? during;

  User? restoredUser;
  Object? restoreError;
  Object? logoutError;
  Object? deleteError;
  int clearSessionCalls = 0;

  @override
  Future<User?> restoreSession() async {
    during?.call();
    if (restoreError != null) throw restoreError!;
    return restoredUser;
  }

  @override
  Future<void> logout() async {
    during?.call();
    if (logoutError != null) throw logoutError!;
  }

  @override
  Future<void> deleteAccount() async {
    during?.call();
    if (deleteError != null) throw deleteError!;
  }

  UpdateProfileRequest? lastUpdateRequest;
  Object? updateError;

  @override
  Future<User> updateProfile(UpdateProfileRequest req) async {
    lastUpdateRequest = req;
    if (updateError != null) throw updateError!;
    return _user.copyWith(name: req.name);
  }

  @override
  Future<void> clearSession() async => clearSessionCalls++;

  @override
  Future<User> login(LoginRequest req) async => _user;

  @override
  Future<User> signUp(SignUpRequest req) async => _user;
}

void main() {
  late FakeAuthRepository repo;
  late ProviderContainer container;

  AuthController notifier() => container.read(authControllerProvider.notifier);
  bool expiredNotified() => container.read(sessionExpiredControllerProvider);

  setUp(() {
    repo = FakeAuthRepository();
    container = ProviderContainer.test(
      overrides: [authRepositoryProvider.overrideWithValue(repo)],
    );
  });

  group('SessionExpiredController', () {
    test('notify 後の consume は 1 回目だけ true を返す', () {
      final c = container.read(sessionExpiredControllerProvider.notifier);
      expect(c.consume(), isFalse);

      c.notify();

      expect(c.consume(), isTrue);
      expect(c.consume(), isFalse);
    });
  });

  group('handleUnauthorized', () {
    test('ログイン済みのとき、トークンを破棄し未ログインにし、セッション切れ通知を立てる (AC-5)', () async {
      repo.restoredUser = _user;
      expect(await container.read(authControllerProvider.future), _user);

      notifier().handleUnauthorized();

      expect(container.read(authControllerProvider), const AsyncData<User?>(null));
      expect(repo.clearSessionCalls, 1);
      expect(expiredNotified(), isTrue);
    });

    test('すでに未ログインのとき（ログアウト後に遅れて届いた 401 など）、通知を立てない', () async {
      expect(await container.read(authControllerProvider.future), isNull);

      notifier().handleUnauthorized();

      expect(container.read(authControllerProvider), const AsyncData<User?>(null));
      expect(expiredNotified(), isFalse);
    });

    test('起動時のセッション復元中に呼ばれたとき、通知を立てず未ログインになる (AC-9)', () async {
      repo
        ..during = (() => notifier().handleUnauthorized())
        ..restoreError = const ApiException.server(statusCode: 401, errorType: ApiErrorType.unauthorized);

      expect(await container.read(authControllerProvider.future), isNull);
      expect(repo.clearSessionCalls, greaterThanOrEqualTo(1));
      expect(expiredNotified(), isFalse);
    });

    test('起動時のセッション復元が失敗したとき、トークンを破棄して未ログインになる (AC-9)', () async {
      repo.restoreError = const ApiException.network();

      expect(await container.read(authControllerProvider.future), isNull);
      expect(repo.clearSessionCalls, 1);
      expect(expiredNotified(), isFalse);
    });
  });

  group('logout', () {
    setUp(() async {
      repo.restoredUser = _user;
      await container.read(authControllerProvider.future);
    });

    test('成功したとき未ログインになり、通知は立てない (AC-10)', () async {
      await notifier().logout();

      expect(container.read(authControllerProvider), const AsyncData<User?>(null));
      expect(expiredNotified(), isFalse);
    });

    test('API が失敗しても未ログインになる (AC-10)', () async {
      repo.logoutError = const ApiException.network();

      await notifier().logout();

      expect(container.read(authControllerProvider), const AsyncData<User?>(null));
      expect(expiredNotified(), isFalse);
    });

    test('処理中に refresh が 401 になり handleUnauthorized が呼ばれても、通知は立てない (AC-10)', () async {
      repo
        ..during = (() => notifier().handleUnauthorized())
        ..logoutError = const ApiException.server(statusCode: 401, errorType: ApiErrorType.unauthorized);

      await notifier().logout();

      expect(container.read(authControllerProvider), const AsyncData<User?>(null));
      expect(expiredNotified(), isFalse);
    });
  });

  group('deleteAccount', () {
    setUp(() async {
      repo.restoredUser = _user;
      await container.read(authControllerProvider.future);
    });

    test('API が失敗しても未ログインになる (AC-11)', () async {
      repo.deleteError = const ApiException.network();

      await notifier().deleteAccount();

      expect(container.read(authControllerProvider), const AsyncData<User?>(null));
      expect(expiredNotified(), isFalse);
    });

    test('処理中に refresh が 401 になり handleUnauthorized が呼ばれても、通知は立てない (AC-11)', () async {
      repo
        ..during = (() => notifier().handleUnauthorized())
        ..deleteError = const ApiException.server(statusCode: 401, errorType: ApiErrorType.unauthorized);

      await notifier().deleteAccount();

      expect(container.read(authControllerProvider), const AsyncData<User?>(null));
      expect(expiredNotified(), isFalse);
    });
  });

  group('ProfileEditController.save', () {
    ProfileEditController editor() =>
        container.read(profileEditControllerProvider.notifier);

    setUp(() {
      // autoDispose のため、テスト中は購読して破棄されないようにする。
      container.listen(profileEditControllerProvider, (_, _) {});
    });

    test('前後の空白を除去して送信し、成功したら AuthController のユーザー名を更新する', () async {
      repo.restoredUser = _user;
      await container.read(authControllerProvider.future);

      await editor().save('  新しい名前  ');

      expect(repo.lastUpdateRequest?.name, '新しい名前');
      expect(container.read(profileEditControllerProvider), isA<AsyncData<void>>());
      expect(container.read(authControllerProvider).value?.name, '新しい名前');
    });

    test('失敗したとき、エラー状態になりユーザー情報は変わらない', () async {
      repo.restoredUser = _user;
      await container.read(authControllerProvider.future);
      const error = ApiException.server(
        statusCode: 400,
        errorType: ApiErrorType.validationError,
        fieldErrors: {'name': '50文字以内で入力してください'},
      );
      repo.updateError = error;

      await editor().save('x');

      expect(container.read(profileEditControllerProvider).error, error);
      expect(container.read(authControllerProvider).value, _user);
    });

    test('更新中に未ログインになっていたら、ユーザー情報を復活させない', () async {
      repo.restoredUser = _user;
      await container.read(authControllerProvider.future);
      notifier().handleUnauthorized();

      await editor().save('新しい名前');

      expect(container.read(authControllerProvider), const AsyncData<User?>(null));
    });
  });
}
