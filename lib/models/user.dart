class User {
  final String id;
  final String name;
  final String email;
  final String role;
  final DateTime createdAt;
  final String? password; // Optional for security reasons

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.createdAt,
    this.password,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'role': role,
      'createdAt': createdAt.toIso8601String(),
      if (password != null) 'password': password,
    };
  }

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      role: json['role'],
      createdAt: DateTime.parse(json['createdAt']),
      password: json['password'],
    );
  }

  // Create a copy of user without password for security
  User withoutPassword() {
    return User(
      id: id,
      name: name,
      email: email,
      role: role,
      createdAt: createdAt,
    );
  }
} 