class User {
  final int id;
  final String nama;
  final String username;
  final String role; // 'admin' atau 'user'
  final DateTime createdAt;

  const User({
    required this.id,
    required this.nama,
    required this.username,
    required this.role,
    required this.createdAt,
  });

  bool get isAdmin => role == 'admin';

  factory User.fromMap(Map<String, dynamic> m) => User(
        id: m['id'] as int,
        nama: m['nama'] as String,
        username: m['username'] as String,
        role: m['role'] as String,
        createdAt: DateTime.parse(m['created_at'] as String),
      );
}
