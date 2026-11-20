import 'package:claude_code_learn/core/network/api_client.dart';
import 'package:claude_code_learn/dto/requests/login_request.dart';
import 'package:claude_code_learn/dto/requests/sign_up_request.dart';
import 'package:claude_code_learn/dto/requests/update_profile_request.dart';
import 'package:claude_code_learn/dto/responses/login_response.dart';
import 'package:claude_code_learn/dto/responses/message_response.dart';
import 'package:claude_code_learn/dto/responses/post_response.dart';
import 'package:claude_code_learn/dto/responses/user_response.dart';

/// テスト用の ApiClient。各メソッドの結果を差し替えられる。
class FakeApiClient implements ApiClient {
  LoginResponse loginResponse = const LoginResponse(
    token: 'access-1',
    refreshToken: 'refresh-1',
    id: 1,
    name: '山田太郎',
    email: 'taro@example.com',
  );
  Object? logoutError;
  Object? deleteMeError;
  Object? updateMeError;
  UpdateProfileRequest? lastUpdateMeRequest;

  int logoutCalls = 0;
  int deleteMeCalls = 0;

  @override
  Future<LoginResponse> login(LoginRequest req) async => loginResponse;

  @override
  Future<LoginResponse> register(SignUpRequest req) async => loginResponse;

  @override
  Future<MessageResponse> logout() async {
    logoutCalls++;
    if (logoutError != null) throw logoutError!;
    return const MessageResponse(message: 'ログアウトしました');
  }

  @override
  Future<void> deleteMe() async {
    deleteMeCalls++;
    if (deleteMeError != null) throw deleteMeError!;
  }

  @override
  Future<UserResponse> updateMe(UpdateProfileRequest req) async {
    lastUpdateMeRequest = req;
    if (updateMeError != null) throw updateMeError!;
    return UserResponse(id: 1, name: req.name, email: 'taro@example.com');
  }

  @override
  Future<UserResponse> getMe() async =>
      const UserResponse(id: 1, name: '山田太郎', email: 'taro@example.com');

  @override
  Future<PostResponse> getPost(int id) => throw UnimplementedError();
}
