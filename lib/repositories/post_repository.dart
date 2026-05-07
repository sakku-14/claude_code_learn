import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../models/post.dart';
import '../services/post_service.dart';

part 'post_repository.g.dart';

class PostRepository {
  const PostRepository(this._service);

  final PostService _service;

  Future<Post> fetchPost(int id) => _service.fetchPost(id);
}

@Riverpod(keepAlive: true)
PostRepository postRepository(Ref ref) =>
    PostRepository(ref.watch(postServiceProvider));
