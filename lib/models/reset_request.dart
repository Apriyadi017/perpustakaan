class ResetRequest {
  final int id;
  final int userId;
  final String status; // 'menunggu' | 'selesai' | 'ditolak'
  final DateTime createdAt;
  final String? nama; // hasil JOIN
  final String? username; // hasil JOIN

  const ResetRequest({
    required this.id,
    required this.userId,
    required this.status,
    required this.createdAt,
    this.nama,
    this.username,
  });

  factory ResetRequest.fromMap(Map<String, dynamic> m) => ResetRequest(
        id: m['id'] as int,
        userId: m['user_id'] as int,
        status: m['status'] as String,
        createdAt: DateTime.parse(m['created_at'] as String),
        nama: m['nama'] as String?,
        username: m['username'] as String?,
      );
}
