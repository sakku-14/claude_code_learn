import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:claude_code_learn/models/post.dart';
import 'package:claude_code_learn/services/post_service.dart';

part 'post_repository.g.dart';

class PostRepository {
  const PostRepository(this._service);

  final PostService _service;

  Future<Post> fetchPost(int id) => _service.fetchPost(id);
}

@Riverpod(keepAlive: true)
PostRepository postRepository(Ref ref) =>
    PostRepository(ref.watch(postServiceProvider));
