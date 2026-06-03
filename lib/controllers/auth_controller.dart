import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:claude_code_learn/dto/requests/login_request.dart';
import 'package:claude_code_learn/dto/requests/sign_up_request.dart';
import 'package:claude_code_learn/models/user.dart';
import 'package:claude_code_learn/repositories/auth_repository.dart';

part 'auth_controller.g.dart';

@Riverpod(keepAlive: true)
class AuthController extends _$AuthController {
  @override
  Future<User?> build() async {
    // TODO(future): await ref.read(authRepositoryProvider).restoreSession()
    return null;
  }

  Future<void> login(String username, String password) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard<User?>(
      () => ref.read(authRepositoryProvider).login(
            LoginRequest(username: username, password: password),
          ),
    );
  }

  Future<void> signUp({
    required String firstName,
    required String lastName,
    required int age,
    required String email,
    required String password,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard<User?>(
      () => ref.read(authRepositoryProvider).signUp(
            SignUpRequest(
              firstName: firstName,
              lastName: lastName,
              age: age,
              email: email,
              password: password,
            ),
          ),
    );
  }
}
