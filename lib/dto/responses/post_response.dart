import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:claude_code_learn/models/post.dart';

part 'post_response.freezed.dart';
part 'post_response.g.dart';

@freezed
abstract class PostResponse with _$PostResponse {
  const factory PostResponse({
    required int id,
    required String title,
    required String body,
    required List<String> tags,
    required PostReactionsResponse reactions,
    required int views,
    required int userId,
  }) = _PostResponse;

  factory PostResponse.fromJson(Map<String, dynamic> json) =>
      _$PostResponseFromJson(json);
}

@freezed
abstract class PostReactionsResponse with _$PostReactionsResponse {
  const factory PostReactionsResponse({
    required int likes,
    required int dislikes,
  }) = _PostReactionsResponse;

  factory PostReactionsResponse.fromJson(Map<String, dynamic> json) =>
      _$PostReactionsResponseFromJson(json);
}

extension PostResponseX on PostResponse {
  Post toDomain() => Post(
        id: id,
        title: title,
        body: body,
        tags: tags,
        reactions: reactions.toDomain(),
        views: views,
        userId: userId,
      );
}

extension PostReactionsResponseX on PostReactionsResponse {
  PostReactions toDomain() => PostReactions(
        likes: likes,
        dislikes: dislikes,
      );
}
