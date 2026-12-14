/// A comment under a post (US-054), at posts/{postId}/comments/{id}.
class Comment {
  final String id;
  final String uid;
  final String name;
  final String text;
  final DateTime createdAt;

  const Comment({
    required this.id,
    required this.uid,
    required this.name,
    required this.text,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'uid': uid,
        'name': name,
        'text': text,
        'createdAt': createdAt.millisecondsSinceEpoch,
      };

  factory Comment.fromJson(String id, Map<String, dynamic> json) => Comment(
        id: id,
        uid: json['uid'] as String? ?? '',
        name: json['name'] as String? ?? '',
        text: json['text'] as String? ?? '',
        createdAt: DateTime.fromMillisecondsSinceEpoch((json['createdAt'] as num?)?.toInt() ?? 0),
      );
}
