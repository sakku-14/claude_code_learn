import 'package:freezed_annotation/freezed_annotation.dart';

part 'post.freezed.dart';

@freezed
abstract class Post with _$Post {
  const factory Post({
    required int id,
    required String title,
    required String body,
    required List<String> tags,
    required PostReactions reactions,
    required int views,
    required int userId,
  }) = _Post;
}

@freezed
abstract class PostReactions with _$PostReactions {
  const factory PostReactions({
    required int likes,
    required int dislikes,
  }) = _PostReactions;
}
