import 'package:flutter/material.dart';
import '../../models/book.dart';
import '../../models/category.dart';
import '../../repositories/book_repo.dart';
import '../../repositories/category_repo.dart';
import '../../utils/ui.dart';
import '../../widgets/book_cover.dart';
import '../../widgets/category_chips.dart';
import 'book_form_screen.dart';
import '../../utils/realtime.dart';

/// CRUD buku (admin): cari, filter kategori, tambah, ubah, hapus.
class AdminBooksScreen extends StatefulWidget {
  const AdminBooksScreen({super.key});

  @override
  State<AdminBooksScreen> createState() => _AdminBooksScreenState();
}

class _AdminBooksScreenState extends State<AdminBooksScreen>
    with RealtimeReload<AdminBooksScreen> {
  @override
  List<String> get watched => const ['books', 'categories'];

  @override
  void onDataChanged() => setState(() {
        _catFuture = CategoryRepo().getAll();
        _reload();
      });

  final _repo = BookRepo();
  late Future<List<Category>> _catFuture = CategoryRepo().getAll();
  late Future<List<Book>> _future;
  String _query = '';
  int? _categoryId;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    _future = _repo.getAll(query: _query, categoryId: _categoryId);
  }

  Future<void> _openForm([Book? book]) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => BookFormScreen(book: book)),
    );
    if (saved == true && mounted) setState(_reload);
  }

  Future<void> _delete(Book b) async {
    final ok = await confirmDialog(
      context,
      title: 'Hapus buku?',
      message:
          '"${b.judul}" beserta riwayat peminjamannya akan dihapus permanen.',
      okLabel: 'Hapus',
      danger: true,
    );
    if (!ok || !mounted) return;
    final err = await _repo.delete(b.id!);
    if (!mounted) return;
    showSnack(context, err ?? 'Buku dihapus');
    if (err == null) setState(_reload);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kelola Buku')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        icon: const Icon(Icons.add),
        label: const Text('Tambah'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Cari judul atau penulis...',
                prefixIcon: Icon(Icons.search),
                isDense: true,
              ),
              onChanged: (v) => setState(() {
                _query = v;
                _reload();
              }),
            ),
          ),
          CategoryChips(
            future: _catFuture,
            selectedId: _categoryId,
            onSelected: (id) => setState(() {
              _categoryId = id;
              _reload();
            }),
          ),
          Expanded(
            child: FutureBuilder<List<Book>>(
              future: _future,
              builder: (context, snap) {
                if (!snap.hasData && !snap.hasError) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snap.hasError) {
                  return Center(child: Text('Error: ${snap.error}'));
                }
                final books = snap.data ?? [];
                if (books.isEmpty) {
                  return const Center(child: Text('Buku tidak ditemukan'));
                }
                return ListView.builder(
                  padding: const EdgeInsets.only(bottom: 88),
                  itemCount: books.length,
                  itemBuilder: (context, i) {
                    final b = books[i];
                    return Card(
                      margin: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 6),
                      child: ListTile(
                        leading: BookCover(title: b.judul),
                        title: Text(b.judul),
                        subtitle: Text(
                            '${b.penulis} • ${b.kategori}\nStok: ${b.stok}'),
                        isThreeLine: true,
                        onTap: () => _openForm(b),
                        trailing: PopupMenuButton<String>(
                          onSelected: (v) {
                            if (v == 'edit') _openForm(b);
                            if (v == 'hapus') _delete(b);
                          },
                          itemBuilder: (_) => const [
                            PopupMenuItem(value: 'edit', child: Text('Ubah')),
                            PopupMenuItem(
                                value: 'hapus', child: Text('Hapus')),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
