import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:claude_code_learn/dto/requests/login_request.dart';
import 'package:claude_code_learn/dto/requests/sign_up_request.dart';
import 'package:claude_code_learn/models/user.dart';
import 'package:claude_code_learn/services/auth_service.dart';

part 'auth_repository.g.dart';

class AuthRepository {
  const AuthRepository(this._service);

  final AuthService _service;

  Future<User> login(LoginRequest req) async {
    final user = await _service.login(req);
    // TODO(future): save token via shared_preferences
    // await _tokenStorage.save(user.token);
    return user;
  }

  Future<User> signUp(SignUpRequest req) async {
    final user = await _service.signUp(req);
    // TODO(future): save token via shared_preferences
    return user;
  }

  // TODO(future): restore session from stored token
  // Future<User?> restoreSession() async { ... }
}

@Riverpod(keepAlive: true)
AuthRepository authRepository(Ref ref) =>
    AuthRepository(ref.watch(authServiceProvider));
