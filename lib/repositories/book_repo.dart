import '../database/db_helper.dart';
import '../models/book.dart';

class BookRepo {
  final _db = DbHelper.instance;

  /// Nama kategori per ID (pengganti JOIN).
  Future<Map<int, String>> _categoryNames() async => {
        for (final c in await _db.rows('categories'))
          c['id'] as int: c['nama'] as String,
      };

  Future<List<Book>> getAll({String query = '', int? categoryId}) async {
    final q = query.trim().toLowerCase();
    final names = await _categoryNames();
    final books = (await _db.rows('books'))
        .where((b) =>
            (categoryId == null || b['category_id'] == categoryId) &&
            ((b['judul'] as String).toLowerCase().contains(q) ||
                (b['penulis'] as String).toLowerCase().contains(q)))
        .map((b) =>
            Book.fromMap({...b, 'kategori_nama': names[b['category_id']]}))
        .toList()
      ..sort((a, b) => a.judul.toLowerCase().compareTo(b.judul.toLowerCase()));
    return books;
  }

  Future<Book?> getById(int id) async {
    final data = (await _db.doc('books', id).get()).data();
    if (data == null) return null;
    final names = await _categoryNames();
    return Book.fromMap(
        {...data, 'kategori_nama': names[data['category_id']]});
  }

  Future<void> insert(Book b) async {
    await _db.insert('books', {
      ...b.toMap(),
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  Future<void> update(Book b) => _db.doc('books', b.id!).update(b.toMap());

  /// Mengembalikan pesan error, atau null jika berhasil.
  /// Buku yang sedang dipinjam tidak boleh dihapus. Riwayat peminjaman
  /// buku tersebut ikut dihapus.
  Future<String?> delete(int id) async {
    final loans =
        await _db.table('loans').where('book_id', isEqualTo: id).get();
    final aktif =
        loans.docs.where((d) => d.data()['status'] == 'dipinjam').length;
    if (aktif > 0) {
      return 'Buku sedang dipinjam ($aktif peminjaman aktif), tidak bisa dihapus.';
    }
    await _db.deleteWhere('loans', 'book_id', id);
    await _db.doc('books', id).delete();
    return null;
  }

  Future<int> count() async =>
      (await _db.table('books').count().get()).count ?? 0;
}
