class CommunityPost {
  final String id;
  final int authorId;
  final String author;
  final String title;
  final String description;
  final String category;
  final String city;
  final DateTime createdAt;
  final List<String> comments;

  const CommunityPost({
    required this.id,
    required this.authorId,
    required this.author,
    required this.title,
    required this.description,
    required this.category,
    required this.city,
    required this.createdAt,
    this.comments = const [],
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'authorId': authorId,
    'author': author,
    'title': title,
    'description': description,
    'category': category,
    'city': city,
    'createdAt': createdAt.toIso8601String(),
    'comments': comments,
  };

  factory CommunityPost.fromMap(Map<String, dynamic> map) => CommunityPost(
    id: map['id'] as String,
    authorId: map['authorId'] as int,
    author: map['author'] as String,
    title: map['title'] as String,
    description: map['description'] as String,
    category: map['category'] as String,
    city: map['city'] as String,
    createdAt: DateTime.parse(map['createdAt'] as String),
    comments: List<String>.from(map['comments'] as List? ?? const []),
  );

  CommunityPost copyWith({
    String? title,
    String? description,
    String? category,
    String? city,
    List<String>? comments,
  }) => CommunityPost(
    id: id,
    authorId: authorId,
    author: author,
    title: title ?? this.title,
    description: description ?? this.description,
    category: category ?? this.category,
    city: city ?? this.city,
    createdAt: createdAt,
    comments: comments ?? this.comments,
  );
}
