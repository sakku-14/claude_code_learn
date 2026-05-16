import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../core/constants/app_constants.dart';
import '../dto/requests/login_request.dart';
import '../dto/requests/sign_up_request.dart';
import '../models/user.dart';

part 'auth_service.g.dart';

class AuthService {
  const AuthService();

  // TODO(future): inject ApiClient here for real API calls
  // Future<User> login(LoginRequest req) async {
  //   try {
  //     return await _api.login(req);
  //   } on DioException catch (e) {
  //     throw (e.error is ApiException)
  //         ? e.error as ApiException
  //         : ApiException.unknown(cause: e);
  //   }
  // }

  Future<User> login(LoginRequest req) async {
    await Future.delayed(AppConstants.mockAuthDelay);
    return User(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: 'ユーザー',
      email: req.email,
    );
  }

  Future<User> signUp(SignUpRequest req) async {
    await Future.delayed(AppConstants.mockAuthDelay);
    return User(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: req.name,
      email: req.email,
    );
  }
}

@Riverpod(keepAlive: true)
AuthService authService(Ref ref) => const AuthService();
