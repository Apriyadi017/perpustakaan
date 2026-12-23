class Loan {
  final int id;
  final int userId;
  final int bookId;
  final DateTime tglPinjam;
  final DateTime tglJatuhTempo;
  final DateTime? tglKembali;
  final String status; // 'dipinjam' atau 'dikembalikan'
  final String? judul; // hasil JOIN
  final String? namaPeminjam; // hasil JOIN

  const Loan({
    required this.id,
    required this.userId,
    required this.bookId,
    required this.tglPinjam,
    required this.tglJatuhTempo,
    this.tglKembali,
    required this.status,
    this.judul,
    this.namaPeminjam,
  });

  bool get aktif => status == 'dipinjam';
  bool get terlambat => aktif && DateTime.now().isAfter(tglJatuhTempo);

  factory Loan.fromMap(Map<String, dynamic> m) => Loan(
        id: m['id'] as int,
        userId: m['user_id'] as int,
        bookId: m['book_id'] as int,
        tglPinjam: DateTime.parse(m['tgl_pinjam'] as String),
        tglJatuhTempo: DateTime.parse(m['tgl_jatuh_tempo'] as String),
        tglKembali: m['tgl_kembali'] == null
            ? null
            : DateTime.parse(m['tgl_kembali'] as String),
        status: m['status'] as String,
        judul: m['judul'] as String?,
        namaPeminjam: m['nama_peminjam'] as String?,
      );
}
