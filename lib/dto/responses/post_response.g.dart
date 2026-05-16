// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'post_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PostResponse _$PostResponseFromJson(Map<String, dynamic> json) =>
    _PostResponse(
      id: (json['id'] as num).toInt(),
      title: json['title'] as String,
      body: json['body'] as String,
      tags: (json['tags'] as List<dynamic>).map((e) => e as String).toList(),
      reactions: PostReactionsResponse.fromJson(
        json['reactions'] as Map<String, dynamic>,
      ),
      views: (json['views'] as num).toInt(),
      userId: (json['userId'] as num).toInt(),
    );

Map<String, dynamic> _$PostResponseToJson(_PostResponse instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'body': instance.body,
      'tags': instance.tags,
      'reactions': instance.reactions,
      'views': instance.views,
      'userId': instance.userId,
    };

_PostReactionsResponse _$PostReactionsResponseFromJson(
  Map<String, dynamic> json,
) => _PostReactionsResponse(
  likes: (json['likes'] as num).toInt(),
  dislikes: (json['dislikes'] as num).toInt(),
);

Map<String, dynamic> _$PostReactionsResponseToJson(
  _PostReactionsResponse instance,
) => <String, dynamic>{'likes': instance.likes, 'dislikes': instance.dislikes};
