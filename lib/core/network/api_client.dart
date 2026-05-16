import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import 'package:claude_code_learn/dto/responses/post_response.dart';

part 'api_client.g.dart';

@RestApi()
abstract class ApiClient {
  factory ApiClient(Dio dio, {String baseUrl}) = _ApiClient;

  @GET('/posts/{id}')
  Future<PostResponse> getPost(@Path('id') int id);
}
