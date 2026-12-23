class Category {
  final int id;
  final String nama;
  final int jumlah; // jumlah buku dalam kategori (hasil subquery)

  const Category({required this.id, required this.nama, this.jumlah = 0});

  factory Category.fromMap(Map<String, dynamic> m) => Category(
        id: m['id'] as int,
        nama: m['nama'] as String,
        jumlah: (m['jumlah'] as int?) ?? 0,
      );
}
