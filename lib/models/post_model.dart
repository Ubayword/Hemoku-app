// lib/models/post_model.dart

// Model untuk data parsial penulis
class Author {
  final int id;
  final String fullname;

  Author({required this.id, required this.fullname});

  factory Author.fromJson(Map<String, dynamic> json) {
    return Author(
      id: json['id'],
      fullname: json['fullname'],
    );
  }
}

// Model utama untuk satu postingan
class Post {
  final int id;
  final String content;
  int likesCount; // Ubah menjadi non-final
  final int commentsCount;
  final Author author;
  bool isLiked; // <-- TAMBAHKAN PROPERTI INI

  Post({
    required this.id,
    required this.content,
    required this.likesCount,
    required this.commentsCount,
    required this.author,
    this.isLiked = false, // <-- Beri nilai default
  });

  factory Post.fromJson(Map<String, dynamic> json) {
    return Post(
      id: json['id'],
      content: json['content'],
      likesCount: json['likes_count'],
      commentsCount: json['comments_count'],
      author: Author.fromJson(json['author']),
      // API Anda tidak memberikan 'is_liked', jadi kita beri default false
      isLiked: json['is_liked'] ?? false,
    );
  }
}