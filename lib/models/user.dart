class User {
  final String id;
  final String name;
  final String email;
  final String passwordHash;
  final String? avatar;
  final String theme; // light | dark
  final String createdAt;

  const User({
    required this.id,
    required this.name,
    required this.email,
    required this.passwordHash,
    this.avatar,
    this.theme = 'light',
    required this.createdAt,
  });

  User copyWith({
    String? id,
    String? name,
    String? email,
    String? passwordHash,
    String? avatar,
    bool clearAvatar = false,
    String? theme,
    String? createdAt,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      passwordHash: passwordHash ?? this.passwordHash,
      avatar: clearAvatar ? null : (avatar ?? this.avatar),
      theme: theme ?? this.theme,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'passwordHash': passwordHash,
        'avatar': avatar,
        'theme': theme,
        'createdAt': createdAt,
      };

  factory User.fromJson(Map<String, dynamic> json) => User(
        id: json['id'] as String,
        name: json['name'] as String,
        email: json['email'] as String,
        passwordHash: json['passwordHash'] as String,
        avatar: json['avatar'] as String?,
        theme: json['theme'] as String? ?? 'light',
        createdAt: json['createdAt'] as String,
      );
}
