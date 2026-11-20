import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import 'package:claude_code_learn/dto/requests/login_request.dart';
import 'package:claude_code_learn/dto/requests/sign_up_request.dart';
import 'package:claude_code_learn/dto/requests/update_profile_request.dart';
import 'package:claude_code_learn/dto/responses/login_response.dart';
import 'package:claude_code_learn/dto/responses/message_response.dart';
import 'package:claude_code_learn/dto/responses/post_response.dart';
import 'package:claude_code_learn/dto/responses/user_response.dart';

part 'api_client.g.dart';

@RestApi()
abstract class ApiClient {
  factory ApiClient(Dio dio, {String baseUrl}) = _ApiClient;

  // NOTE: dummyjson 向けの旧エンドポイント。base URL 変更により本バックエンドでは
  // 動作しないが、Post 機能のコンパイル維持のため残置（本タスク対象外）。
  @GET('/posts/{id}')
  Future<PostResponse> getPost(@Path('id') int id);

  @POST('/auth/register')
  Future<LoginResponse> register(@Body() SignUpRequest req);

  @POST('/auth/login')
  Future<LoginResponse> login(@Body() LoginRequest req);

  @POST('/auth/logout')
  Future<MessageResponse> logout();

  @GET('/users/me')
  Future<UserResponse> getMe();

  @PATCH('/users/me')
  Future<UserResponse> updateMe(@Body() UpdateProfileRequest req);

  @DELETE('/users/me')
  Future<void> deleteMe();
}
