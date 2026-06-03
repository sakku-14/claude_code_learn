import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:claude_code_learn/core/network/api_client.dart';
import 'package:claude_code_learn/core/network/api_exception.dart';
import 'package:claude_code_learn/core/network/dio_client.dart';
import 'package:claude_code_learn/dto/requests/login_request.dart';
import 'package:claude_code_learn/dto/requests/sign_up_request.dart';
import 'package:claude_code_learn/dto/responses/login_response.dart';
import 'package:claude_code_learn/dto/responses/user_response.dart';
import 'package:claude_code_learn/models/user.dart';

part 'auth_service.g.dart';

class AuthService {
  AuthService(this._api);

  final ApiClient _api;

  Future<User> login(LoginRequest req) async {
    try {
      final response = await _api.login(req);
      return response.toDomain();
    } on DioException catch (e) {
      throw (e.error is ApiException)
          ? e.error as ApiException
          : ApiException.unknown(cause: e);
    }
  }

  Future<User> signUp(SignUpRequest req) async {
    try {
      final response = await _api.signUp(req);
      return response.toDomain();
    } on DioException catch (e) {
      throw (e.error is ApiException)
          ? e.error as ApiException
          : ApiException.unknown(cause: e);
    }
  }
}

@Riverpod(keepAlive: true)
AuthService authService(Ref ref) => AuthService(ref.watch(apiClientProvider));
