import '../database/db_helper.dart';
import '../models/category.dart';

class CategoryRepo {
  final _db = DbHelper.instance;

  /// Semua kategori beserta jumlah bukunya.
  Future<List<Category>> getAll() async {
    final books = await _db.rows('books');
    final list = (await _db.rows('categories'))
        .map((c) => Category.fromMap({
              ...c,
              'jumlah':
                  books.where((b) => b['category_id'] == c['id']).length,
            }))
        .toList()
      ..sort((a, b) => a.nama.toLowerCase().compareTo(b.nama.toLowerCase()));
    return list;
  }

  /// Mengembalikan pesan error, atau null jika berhasil.
  Future<String?> add(String nama) async {
    final n = nama.trim();
    if (await _nameTaken(n)) return 'Kategori "$n" sudah ada';
    await _db.insert('categories', {'nama': n});
    return null;
  }

  Future<String?> update(int id, String nama) async {
    final n = nama.trim();
    if (await _nameTaken(n, exceptId: id)) return 'Kategori "$n" sudah ada';
    await _db.doc('categories', id).update({'nama': n});
    return null;
  }

  Future<String?> delete(int id) async {
    final used =
        (await _db.table('books').where('category_id', isEqualTo: id).get())
            .size;
    if (used > 0) {
      return 'Kategori masih dipakai oleh $used buku. Pindahkan bukunya dulu.';
    }
    await _db.doc('categories', id).delete();
    return null;
  }

  Future<bool> _nameTaken(String nama, {int? exceptId}) async =>
      (await _db.rows('categories')).any((c) =>
          c['id'] != exceptId &&
          (c['nama'] as String).toLowerCase() == nama.toLowerCase());
}
