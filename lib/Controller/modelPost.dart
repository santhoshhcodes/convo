
class Post {
  String id;
  String username;
  String content;
  String? image;
  List<String> likes;
  List<Comment> comments;
  DateTime createdAt;

  Post({
    required this.id,
    required this.username,
    required this.content,
    this.image,
    required this.likes,
    required this.comments,
    required this.createdAt,
  });

  factory Post.fromJson(Map<String, dynamic> json) {
    return Post(
      id: json['_id'] ?? '',
      username: json['username'] ?? 'Unknown',
      content: json['content'] ?? '',
      image: json['image'],
      likes: List<String>.from(json['likes'] ?? []),
      comments: (json['comments'] as List? ?? []).map((c) => Comment.fromJson(c)).toList(),
      createdAt: DateTime.parse(json['createdAt']),
    );
  }

  bool get hasImage => image != null && image!.isNotEmpty;
  bool isLikedBy(String userId) => likes.contains(userId);
}

class Comment {
  String username;
  String text;
  DateTime createdAt;

  Comment({
    required this.username,
    required this.text,
    required this.createdAt,
  });

  factory Comment.fromJson(Map<String, dynamic> json) {
    return Comment(
      username: json['username'] ?? 'Unknown',
      text: json['comment'] ?? '',
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
}