import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:claude_code_learn/models/post.dart';
import 'package:claude_code_learn/repositories/post_repository.dart';

part 'post_controller.g.dart';

@riverpod
class PostController extends _$PostController {
  @override
  Future<Post> build(int id) {
    final repo = ref.watch(postRepositoryProvider);
    return repo.fetchPost(id);
  }
}
