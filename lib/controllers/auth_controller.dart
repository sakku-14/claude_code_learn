import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../dto/requests/login_request.dart';
import '../dto/requests/sign_up_request.dart';
import '../models/user.dart';
import '../repositories/auth_repository.dart';

part 'auth_controller.g.dart';

@Riverpod(keepAlive: true)
class AuthController extends _$AuthController {
  @override
  Future<User?> build() async {
    // TODO(future): await ref.read(authRepositoryProvider).restoreSession()
    return null;
  }

  Future<void> login(String email, String password) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard<User?>(
      () => ref.read(authRepositoryProvider).login(
            LoginRequest(email: email, password: password),
          ),
    );
  }

  Future<void> signUp(String name, String email, String password) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard<User?>(
      () => ref.read(authRepositoryProvider).signUp(
            SignUpRequest(name: name, email: email, password: password),
          ),
    );
  }
}
