import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/book.dart';
import '../../providers/auth_provider.dart';
import '../../repositories/book_repo.dart';
import '../../repositories/loan_repo.dart';
import '../../utils/ui.dart';
import '../../widgets/book_cover.dart';
import '../../utils/realtime.dart';

class UserBookDetail extends StatefulWidget {
  final int bookId;
  const UserBookDetail({super.key, required this.bookId});

  @override
  State<UserBookDetail> createState() => _UserBookDetailState();
}

class _UserBookDetailState extends State<UserBookDetail>
    with RealtimeReload<UserBookDetail> {
  @override
  List<String> get watched => const ['books', 'categories'];

  @override
  void onDataChanged() => _load();

  final _books = BookRepo();
  final _loans = LoanRepo();
  Book? _book;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final b = await _books.getById(widget.bookId);
    if (mounted) setState(() => _book = b);
  }

  Future<void> _borrow() async {
    final userId = context.read<AuthProvider>().user!.id;
    setState(() => _busy = true);
    final err = await _loans.borrow(userId, widget.bookId);
    if (!mounted) return;
    setState(() => _busy = false);
    showSnack(context,
        err ?? 'Berhasil dipinjam. Kembalikan dalam ${LoanRepo.lamaPinjamHari} hari.');
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final b = _book;
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Buku')),
      body: b == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Center(
                    child: BookCover(title: b.judul, width: 130, height: 180)),
                const SizedBox(height: 20),
                Text(b.judul, style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 4),
                Text(b.penulis, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    Chip(label: Text(b.kategori ?? '-')),
                    Chip(label: Text('Tahun ${b.tahun}')),
                    if (b.penerbit.isNotEmpty)
                      Chip(label: Text(b.penerbit)),
                    Chip(
                      label: Text(b.tersedia ? 'Stok ${b.stok}' : 'Habis'),
                      backgroundColor: b.tersedia
                          ? Colors.green.shade100
                          : Colors.red.shade100,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(b.deskripsi.isEmpty ? 'Tidak ada deskripsi.' : b.deskripsi),
                const SizedBox(height: 28),
                FilledButton.icon(
                  onPressed: (!b.tersedia || _busy) ? null : _borrow,
                  icon: const Icon(Icons.bookmark_add),
                  label: Text(b.tersedia ? 'Pinjam Buku' : 'Stok Habis'),
                ),
                const SizedBox(height: 8),
                Text(
                  'Maksimal ${LoanRepo.maxPinjam} buku sekaligus, '
                  'lama pinjam ${LoanRepo.lamaPinjamHari} hari.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
    );
  }
}
