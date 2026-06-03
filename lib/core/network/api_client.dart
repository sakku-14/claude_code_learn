import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import 'package:claude_code_learn/dto/requests/login_request.dart';
import 'package:claude_code_learn/dto/requests/sign_up_request.dart';
import 'package:claude_code_learn/dto/responses/login_response.dart';
import 'package:claude_code_learn/dto/responses/post_response.dart';
import 'package:claude_code_learn/dto/responses/user_response.dart';

part 'api_client.g.dart';

@RestApi()
abstract class ApiClient {
  factory ApiClient(Dio dio, {String baseUrl}) = _ApiClient;

  @GET('/posts/{id}')
  Future<PostResponse> getPost(@Path('id') int id);

  @POST('/auth/login')
  Future<LoginResponse> login(@Body() LoginRequest req);

  @POST('/users/add')
  Future<UserResponse> signUp(@Body() SignUpRequest req);
}
