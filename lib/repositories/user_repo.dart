import '../database/db_helper.dart';
import '../models/user.dart';
import '../utils/password_helper.dart';

class UserRepo {
  final _db = DbHelper.instance;

  Future<bool> usernameExists(String username) async =>
      (await _db.usernameDoc(username.trim().toLowerCase()).get()).exists;

  Future<User> create({
    required String nama,
    required String username,
    required String password,
    String role = 'user',
  }) {
    final salt = PasswordHelper.generateSalt();
    final uname = username.trim().toLowerCase();
    final data = <String, dynamic>{
      'nama': nama.trim(),
      'username': uname,
      'password_hash': PasswordHelper.hash(password, salt),
      'salt': salt,
      'role': role,
      'created_at': DateTime.now().toIso8601String(),
      'active_books': <int>[],
    };
    return _db.db.runTransaction((tx) async {
      final nameRef = _db.usernameDoc(uname);
      if ((await tx.get(nameRef)).exists) {
        throw StateError('Username sudah dipakai');
      }
      final id = await _db.nextId(tx, 'users');
      tx.set(_db.counter('users'), {'last': id});
      tx.set(_db.doc('users', id), {...data, 'id': id});
      tx.set(nameRef, {'user_id': id});
      return User.fromMap({...data, 'id': id});
    });
  }

  /// Mengembalikan User jika username + password cocok, selain itu null.
  Future<User?> authenticate(String username, String password) async {
    final ref = await _db.usernameDoc(username.trim().toLowerCase()).get();
    final id = ref.data()?['user_id'] as int?;
    if (id == null) return null;
    final row = (await _db.doc('users', id).get()).data();
    if (row == null) return null;
    final ok = PasswordHelper.verify(
        password, row['salt'] as String, row['password_hash'] as String);
    return ok ? User.fromMap(row) : null;
  }

  Future<User?> getById(int id) async {
    final data = (await _db.doc('users', id).get()).data();
    return data == null ? null : User.fromMap(data);
  }

  Future<List<User>> getAll() async {
    final users = (await _db.rows('users')).map(User.fromMap).toList()
      ..sort((a, b) {
        if (a.isAdmin != b.isAdmin) return a.isAdmin ? -1 : 1;
        return a.nama.toLowerCase().compareTo(b.nama.toLowerCase());
      });
    return users;
  }

  Future<int> count() async =>
      (await _db.table('users').count().get()).count ?? 0;

  /// Admin mengubah role pengguna lain. Mengembalikan pesan error / null.
  Future<String?> setRole(int id, String role, {required int actorId}) async {
    if (id == actorId) return 'Anda tidak bisa mengubah role akun sendiri';
    await _db.doc('users', id).update({'role': role});
    return null;
  }

  /// Admin menghapus pengguna lain. Mengembalikan pesan error / null.
  Future<String?> delete(int id, {required int actorId}) async {
    if (id == actorId) return 'Anda tidak bisa menghapus akun sendiri';
    final error = await _db.db.runTransaction<String?>((tx) async {
      final userRef = _db.doc('users', id);
      final user = (await tx.get(userRef)).data();
      if (user == null) return 'Pengguna tidak ditemukan';
      final aktif = (user['active_books'] as List?)?.length ?? 0;
      if (aktif > 0) {
        return 'Pengguna masih meminjam $aktif buku. Kembalikan dulu bukunya.';
      }
      tx.delete(userRef);
      tx.delete(_db.usernameDoc(user['username'] as String));
      return null;
    });
    if (error != null) return error;
    // Riwayat peminjaman dan permintaan reset ikut terhapus.
    await _db.deleteWhere('loans', 'user_id', id);
    await _db.deleteWhere('reset_requests', 'user_id', id);
    return null;
  }

  Future<void> updateNama(int id, String nama) =>
      _db.doc('users', id).update({'nama': nama.trim()});

  /// Mengembalikan pesan error, atau null jika berhasil.
  Future<String?> changePassword(
      int id, String oldPassword, String newPassword) async {
    final ref = _db.doc('users', id);
    final row = (await ref.get()).data();
    if (row == null) return 'Pengguna tidak ditemukan';
    final ok = PasswordHelper.verify(oldPassword, row['salt'] as String,
        row['password_hash'] as String);
    if (!ok) return 'Password lama salah';
    final salt = PasswordHelper.generateSalt();
    await ref.update({
      'salt': salt,
      'password_hash': PasswordHelper.hash(newPassword, salt),
    });
    return null;
  }
}
