import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'package:claude_code_learn/controllers/post_controller.dart';
import 'package:claude_code_learn/views/widgets/api_error_view.dart';

class PostScreen extends HookConsumerWidget {
  const PostScreen({required this.id, super.key});

  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncPost = ref.watch(postControllerProvider(id));
    return Scaffold(
      appBar: AppBar(
        title: Text('Post #$id'),
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: Icon(Icons.arrow_back_ios),
        ),
      ),
      body: Center(
        child: asyncPost.when(
          data: (post) => SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(post.title, style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 12),
                Text(post.body),
                const SizedBox(height: 12),
                Text('tags: ${post.tags.join(", ")}'),
                const SizedBox(height: 4),
                Text(
                  'likes: ${post.reactions.likes} / dislikes: ${post.reactions.dislikes}',
                ),
                const SizedBox(height: 4),
                Text('views: ${post.views} / userId: ${post.userId}'),
              ],
            ),
          ),
          loading: () => const CircularProgressIndicator(),
          error: (e, _) => ApiErrorView(
            error: e,
            onRetry: () => ref.invalidate(postControllerProvider(id)),
          ),
        ),
      ),
    );
  }
}
