import 'package:cloud_firestore/cloud_firestore.dart';
import '../utils/password_helper.dart';

typedef Doc = DocumentReference<Map<String, dynamic>>;

/// Akses database online (Cloud Firestore).
///
/// Setiap "tabel" adalah satu koleksi. ID dokumen berupa angka berurutan
/// yang disimpan di koleksi `counters`, mirip AUTOINCREMENT di SQL.
class DbHelper {
  DbHelper._();
  static final DbHelper instance = DbHelper._();

  /// Daftar koleksi yang boleh dilihat di layar "Lihat Database".
  static const tables = ['users', 'categories', 'books', 'loans', 'reset_requests'];

  FirebaseFirestore get db => FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> table(String name) =>
      db.collection(name);

  Doc doc(String name, int id) => table(name).doc('$id');

  Doc counter(String name) => table('counters').doc(name);

  /// Dokumen penjaga agar username tidak dobel.
  Doc usernameDoc(String username) =>
      table('usernames').doc('u_${Uri.encodeComponent(username)}');

  /// ID berikutnya. Harus dipanggil sebelum ada penulisan di transaksi.
  Future<int> nextId(Transaction tx, String name) async {
    final snap = await tx.get(counter(name));
    return ((snap.data()?['last'] as int?) ?? 0) + 1;
  }

  /// Menambah satu dokumen dengan ID otomatis.
  Future<int> insert(String name, Map<String, dynamic> data) {
    return db.runTransaction((tx) async {
      final id = await nextId(tx, name);
      tx.set(counter(name), {'last': id});
      tx.set(doc(name, id), {...data, 'id': id});
      return id;
    });
  }

  /// Seluruh isi koleksi, urut berdasarkan ID.
  Future<List<Map<String, dynamic>>> rows(String name) async {
    final snap = await table(name).get();
    return snap.docs.map((d) => d.data()).toList()
      ..sort((a, b) => (a['id'] as int).compareTo(b['id'] as int));
  }

  /// Menghapus semua dokumen yang field-nya bernilai [value].
  Future<void> deleteWhere(String name, String field, Object value) async {
    final snap = await table(name).where(field, isEqualTo: value).get();
    for (var i = 0; i < snap.docs.length; i += 500) {
      final batch = db.batch(); // satu batch maksimal 500 operasi
      for (final d in snap.docs.skip(i).take(500)) {
        batch.delete(d.reference);
      }
      await batch.commit();
    }
  }

  /// Data awal: 1 akun admin, beberapa kategori dan buku contoh.
  /// Hanya berjalan sekali, saat database masih kosong.
  Future<void> seed() async {
    final marker = counter('seed');
    final salt = PasswordHelper.generateSalt();
    final now = DateTime.now().toIso8601String();

    await db.runTransaction((tx) async {
      if ((await tx.get(marker)).exists) return;

      void put(String name, int id, Map<String, dynamic> data) =>
          tx.set(doc(name, id), {...data, 'id': id});

      // Akun admin default
      put('users', 1, {
        'nama': 'Administrator',
        'username': 'admin',
        'password_hash': PasswordHelper.hash('admin123', salt),
        'salt': salt,
        'role': 'admin',
        'created_at': now,
        'active_books': <int>[],
      });
      tx.set(usernameDoc('admin'), {'user_id': 1});

      // Kategori
      const kategori = ['Novel', 'Teknologi', 'Pengembangan Diri', 'Sejarah'];
      for (var i = 0; i < kategori.length; i++) {
        put('categories', i + 1, {'nama': kategori[i]});
      }

      // Buku contoh
      final books = [
        ['Laskar Pelangi', 'Andrea Hirata', 'Bentang Pustaka', 2005, 'Novel', 3,
          'Kisah sepuluh anak Belitung yang berjuang mendapatkan pendidikan.'],
        ['Bumi Manusia', 'Pramoedya Ananta Toer', 'Lentera Dipantara', 1980, 'Novel', 2,
          'Novel sejarah tentang Minke di masa kolonial Hindia Belanda.'],
        ['Cantik Itu Luka', 'Eka Kurniawan', 'Gramedia', 2002, 'Novel', 2,
          'Novel tentang keluarga Dewi Ayu dengan latar sejarah Indonesia.'],
        ['Clean Code', 'Robert C. Martin', 'Prentice Hall', 2008, 'Teknologi', 2,
          'Panduan menulis kode yang rapi dan mudah dirawat.'],
        ['Belajar Flutter', 'Tim Pengembang', 'Informatika', 2022, 'Teknologi', 4,
          'Dasar-dasar membuat aplikasi mobile dengan Flutter.'],
        ['Atomic Habits', 'James Clear', 'Gramedia', 2018, 'Pengembangan Diri', 3,
          'Membangun kebiasaan baik lewat perubahan kecil yang konsisten.'],
        ['Filosofi Teras', 'Henry Manampiring', 'Kompas', 2018, 'Pengembangan Diri', 2,
          'Pengantar filsafat Stoa untuk menghadapi masalah sehari-hari.'],
        ['Sapiens', 'Yuval Noah Harari', 'KPG', 2011, 'Sejarah', 2,
          'Sejarah singkat umat manusia dari zaman purba hingga modern.'],
      ];
      for (var i = 0; i < books.length; i++) {
        final b = books[i];
        put('books', i + 1, {
          'judul': b[0],
          'penulis': b[1],
          'penerbit': b[2],
          'tahun': b[3],
          'category_id': kategori.indexOf(b[4] as String) + 1,
          'stok': b[5],
          'deskripsi': b[6],
          'created_at': now,
        });
      }

      tx.set(counter('users'), {'last': 1});
      tx.set(counter('categories'), {'last': kategori.length});
      tx.set(counter('books'), {'last': books.length});
      tx.set(marker, {'at': now});
    });
  }
}
