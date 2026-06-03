import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:claude_code_learn/models/user.dart';

part 'login_response.freezed.dart';
part 'login_response.g.dart';

@freezed
abstract class LoginResponse with _$LoginResponse {
  const factory LoginResponse({
    required int id,
    required String username,
    required String email,
    required String firstName,
    required String lastName,
    required String accessToken,
    required String refreshToken,
  }) = _LoginResponse;

  factory LoginResponse.fromJson(Map<String, dynamic> json) =>
      _$LoginResponseFromJson(json);
}

extension LoginResponseX on LoginResponse {
  User toDomain() => User(
        id: id.toString(),
        firstName: firstName,
        lastName: lastName,
        age: 0,
        email: email,
      );
}
