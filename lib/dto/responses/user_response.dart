import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:claude_code_learn/models/user.dart';

part 'user_response.freezed.dart';
part 'user_response.g.dart';

@freezed
abstract class UserResponse with _$UserResponse {
  const factory UserResponse({
    required int id,
    required String firstName,
    required String lastName,
    required int age,
    required String email,
  }) = _UserResponse;

  factory UserResponse.fromJson(Map<String, dynamic> json) =>
      _$UserResponseFromJson(json);
}

extension UserResponseX on UserResponse {
  User toDomain() => User(
        id: id.toString(),
        firstName: firstName,
        lastName: lastName,
        age: age,
        email: email,
      );
}
