import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../core/network/api_client.dart';
import '../core/network/api_exception.dart';
import '../core/network/dio_client.dart';
import '../models/post.dart';

part 'post_service.g.dart';

class PostService {
  PostService(this._api);

  final ApiClient _api;

  Future<Post> fetchPost(int id) async {
    try {
      return await _api.getPost(id);
    } on DioException catch (e) {
      throw (e.error is ApiException)
          ? e.error as ApiException
          : ApiException.unknown(cause: e);
    }
  }
}

@Riverpod(keepAlive: true)
PostService postService(Ref ref) => PostService(ref.watch(apiClientProvider));
