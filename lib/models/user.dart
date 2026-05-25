import 'package:freezed_annotation/freezed_annotation.dart';

part 'user.freezed.dart';

@freezed
abstract class User with _$User {
  const factory User({
    required String id,
    required String firstName,
    required String lastName,
    required int age,
    required String email,
    // TODO(future): add token field for persistent auth
  }) = _User;
}
