// lib/models/comment_model.dart
import 'package:hemoku/models/post_model.dart'; // Kita akan gunakan lagi model Author

class Comment {
  final int id;
  final String content;
  final Author author;

  Comment({
    required this.id,
    required this.content,
    required this.author,
  });

  factory Comment.fromJson(Map<String, dynamic> json) {
    return Comment(
      id: json['id'],
      content: json['content'],
      author: Author.fromJson(json['author']),
    );
  }
}