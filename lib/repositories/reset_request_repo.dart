import '../database/db_helper.dart';
import '../models/reset_request.dart';
import '../utils/password_helper.dart';

class ResetRequestRepo {
  final _db = DbHelper.instance;

  /// Pengguna mengirim permintaan. Mengembalikan pesan error, atau null jika berhasil.
  Future<String?> create(String username) async {
    final ref = await _db.usernameDoc(username.trim().toLowerCase()).get();
    final userId = ref.data()?['user_id'] as int?;
    if (userId == null) return 'Username tidak ditemukan';

    final mine = await _db
        .table('reset_requests')
        .where('user_id', isEqualTo: userId)
        .get();
    if (mine.docs.any((d) => d.data()['status'] == 'menunggu')) {
      return 'Permintaan Anda sudah dikirim. Mohon tunggu admin memprosesnya.';
    }
    await _db.insert('reset_requests', {
      'user_id': userId,
      'status': 'menunggu',
      'created_at': DateTime.now().toIso8601String(),
      'handled_at': null,
    });
    return null;
  }

  Future<List<ResetRequest>> getPending() async {
    final users = {
      for (final u in await _db.rows('users')) u['id']: u,
    };
    return (await _db.rows('reset_requests'))
        .where((r) => r['status'] == 'menunggu')
        .map((r) => ResetRequest.fromMap({
              ...r,
              'nama': users[r['user_id']]?['nama'],
              'username': users[r['user_id']]?['username'],
            }))
        .toList();
  }

  Future<int> countPending() async =>
      (await _db
              .table('reset_requests')
              .where('status', isEqualTo: 'menunggu')
              .count()
              .get())
          .count ??
      0;

  /// Admin menyetujui: password pengguna diganti dengan password sementara.
  /// Mengembalikan password sementara, atau null jika permintaan sudah tidak berlaku.
  Future<String?> approve(int requestId) {
    final temp = PasswordHelper.generateTemp();
    final salt = PasswordHelper.generateSalt();
    return _db.db.runTransaction<String?>((tx) async {
      final reqRef = _db.doc('reset_requests', requestId);
      final req = (await tx.get(reqRef)).data();
      if (req == null || req['status'] != 'menunggu') return null;

      tx.update(_db.doc('users', req['user_id'] as int), {
        'salt': salt,
        'password_hash': PasswordHelper.hash(temp, salt),
      });
      tx.update(reqRef, {
        'status': 'selesai',
        'handled_at': DateTime.now().toIso8601String(),
      });
      return temp;
    });
  }

  Future<void> reject(int requestId) {
    return _db.db.runTransaction((tx) async {
      final reqRef = _db.doc('reset_requests', requestId);
      final req = (await tx.get(reqRef)).data();
      if (req == null || req['status'] != 'menunggu') return;
      tx.update(reqRef, {
        'status': 'ditolak',
        'handled_at': DateTime.now().toIso8601String(),
      });
    });
  }
}
