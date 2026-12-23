import '../database/db_helper.dart';
import '../models/loan.dart';

class LoanRepo {
  final _db = DbHelper.instance;

  static const int maxPinjam = 3;
  static const int lamaPinjamHari = 7;

  /// Mengembalikan pesan error, atau null jika berhasil.
  /// Memakai transaksi agar stok tetap benar walau dipinjam dari banyak HP.
  Future<String?> borrow(int userId, int bookId) {
    return _db.db.runTransaction<String?>((tx) async {
      final userRef = _db.doc('users', userId);
      final bookRef = _db.doc('books', bookId);
      final user = (await tx.get(userRef)).data();
      final book = (await tx.get(bookRef)).data();
      if (user == null) return 'Pengguna tidak ditemukan';
      if (book == null) return 'Buku tidak ditemukan';
      if ((book['stok'] as int) <= 0) return 'Stok buku habis';

      final active = List<int>.from(user['active_books'] ?? const []);
      if (active.length >= maxPinjam) {
        return 'Maksimal $maxPinjam buku dipinjam sekaligus';
      }
      if (active.contains(bookId)) return 'Anda sudah meminjam buku ini';

      final id = await _db.nextId(tx, 'loans');
      final now = DateTime.now();
      tx.set(_db.counter('loans'), {'last': id});
      tx.set(_db.doc('loans', id), {
        'id': id,
        'user_id': userId,
        'book_id': bookId,
        'tgl_pinjam': now.toIso8601String(),
        'tgl_jatuh_tempo':
            now.add(const Duration(days: lamaPinjamHari)).toIso8601String(),
        'tgl_kembali': null,
        'status': 'dipinjam',
      });
      tx.update(userRef, {'active_books': [...active, bookId]});
      tx.update(bookRef, {'stok': (book['stok'] as int) - 1});
      return null;
    });
  }

  /// Mengembalikan pesan error, atau null jika berhasil.
  Future<String?> returnLoan(int loanId) {
    return _db.db.runTransaction<String?>((tx) async {
      final loanRef = _db.doc('loans', loanId);
      final loan = (await tx.get(loanRef)).data();
      if (loan == null) return 'Data peminjaman tidak ditemukan';
      if (loan['status'] != 'dipinjam') return 'Buku sudah dikembalikan';

      final userRef = _db.doc('users', loan['user_id'] as int);
      final bookRef = _db.doc('books', loan['book_id'] as int);
      final user = (await tx.get(userRef)).data();
      final book = (await tx.get(bookRef)).data();

      tx.update(loanRef, {
        'status': 'dikembalikan',
        'tgl_kembali': DateTime.now().toIso8601String(),
      });
      if (user != null) {
        final active = List<int>.from(user['active_books'] ?? const [])
          ..remove(loan['book_id']);
        tx.update(userRef, {'active_books': active});
      }
      if (book != null) {
        tx.update(bookRef, {'stok': (book['stok'] as int) + 1});
      }
      return null;
    });
  }

  /// Menambahkan judul buku dan nama peminjam (pengganti JOIN).
  Future<List<Loan>> _join(Iterable<Map<String, dynamic>> loans) async {
    final judul = {
      for (final b in await _db.rows('books')) b['id']: b['judul'],
    };
    final nama = {
      for (final u in await _db.rows('users')) u['id']: u['nama'],
    };
    return loans
        .map((l) => Loan.fromMap({
              ...l,
              'judul': judul[l['book_id']],
              'nama_peminjam': nama[l['user_id']],
            }))
        .toList()
      ..sort((a, b) => b.id.compareTo(a.id));
  }

  /// filter: 'semua' | 'aktif' | 'terlambat' | 'selesai'
  Future<List<Loan>> getAll({String filter = 'semua', int? limit}) async {
    var list = await _join(await _db.rows('loans'));
    switch (filter) {
      case 'aktif':
        list = list.where((l) => l.aktif).toList();
        break;
      case 'terlambat':
        list = list.where((l) => l.terlambat).toList();
        break;
      case 'selesai':
        list = list.where((l) => l.status == 'dikembalikan').toList();
        break;
    }
    return limit == null ? list : list.take(limit).toList();
  }

  Future<List<Loan>> getByUser(int userId) async {
    final snap =
        await _db.table('loans').where('user_id', isEqualTo: userId).get();
    return _join(snap.docs.map((d) => d.data()));
  }

  Future<int> countActive() async =>
      (await _db
              .table('loans')
              .where('status', isEqualTo: 'dipinjam')
              .count()
              .get())
          .count ??
      0;

  Future<int> countOverdue() async =>
      (await getAll(filter: 'terlambat')).length;
}
