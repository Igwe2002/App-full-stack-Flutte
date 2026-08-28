import '../../domain/entities/post.dart';

class PostModel {
  final int id;
  final String title;
  final String body;
  final int likes;
  final int views;

  const PostModel({
    required this.id,
    required this.title,
    required this.body,
    required this.likes,
    required this.views,
  });

  factory PostModel.fromJson(Map<String, dynamic> json) {
    final reactions = json['reactions'] as Map<String, dynamic>?;
    return PostModel(
      id: json['id'] as int,
      title: json['title'] as String? ?? '',
      body: json['body'] as String? ?? '',
      likes: reactions?['likes'] as int? ?? 0,
      views: json['views'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'body': body,
        'reactions': {'likes': likes},
        'views': views,
      };

  Post toEntity() => Post(id: id, title: title, body: body, likes: likes, views: views);
}
