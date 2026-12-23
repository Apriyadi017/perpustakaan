class Book {
  final int? id;
  final String judul;
  final String penulis;
  final String penerbit;
  final int tahun;
  final int categoryId;
  final int stok;
  final String deskripsi;
  final String? kategori; // nama kategori (hasil JOIN)

  const Book({
    this.id,
    required this.judul,
    required this.penulis,
    this.penerbit = '',
    required this.tahun,
    required this.categoryId,
    required this.stok,
    this.deskripsi = '',
    this.kategori,
  });

  bool get tersedia => stok > 0;

  factory Book.fromMap(Map<String, dynamic> m) => Book(
        id: m['id'] as int,
        judul: m['judul'] as String,
        penulis: m['penulis'] as String,
        penerbit: m['penerbit'] as String,
        tahun: m['tahun'] as int,
        categoryId: m['category_id'] as int,
        stok: m['stok'] as int,
        deskripsi: m['deskripsi'] as String,
        kategori: m['kategori_nama'] as String?,
      );

  Map<String, dynamic> toMap() => {
        'judul': judul,
        'penulis': penulis,
        'penerbit': penerbit,
        'tahun': tahun,
        'category_id': categoryId,
        'stok': stok,
        'deskripsi': deskripsi,
      };
}
