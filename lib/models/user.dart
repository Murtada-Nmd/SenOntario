class User {
  final int? id;
  final String name;
  final String email;
  final String phone;
  final String city;
  final String bio;
  final DateTime createdAt;

  const User({
    this.id,
    required this.name,
    required this.email,
    required this.phone,
    this.city = '',
    this.bio = '',
    required this.createdAt,
  });

  // Convertir un utilisateur en Map pour SQLite
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'city': city,
      'bio': bio,
      'created_at': createdAt.toIso8601String(),
    };
  }

  // Créer un utilisateur depuis SQLite
  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'] as int?,
      name: map['name'] as String,
      email: map['email'] as String,
      phone: map['phone'] as String,
      city: map['city'] as String? ?? '',
      bio: map['bio'] as String? ?? '',
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  // Créer une copie avec des informations modifiées
  User copyWith({
    int? id,
    String? name,
    String? email,
    String? phone,
    String? city,
    String? bio,
    DateTime? createdAt,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      city: city ?? this.city,
      bio: bio ?? this.bio,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
