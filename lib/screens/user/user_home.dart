import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/book.dart';
import '../../models/category.dart';
import '../../providers/auth_provider.dart';
import '../../repositories/book_repo.dart';
import '../../repositories/category_repo.dart';
import '../../widgets/book_cover.dart';
import '../../widgets/category_chips.dart';
import '../../widgets/hero_banner.dart';
import 'user_book_detail.dart';
import '../../utils/realtime.dart';

/// Katalog buku untuk role USER.
class UserHome extends StatefulWidget {
  const UserHome({super.key});

  @override
  State<UserHome> createState() => _UserHomeState();
}

class _UserHomeState extends State<UserHome>
    with RealtimeReload<UserHome> {
  @override
  List<String> get watched => const ['books', 'categories'];

  @override
  void onDataChanged() => setState(() {
        _catFuture = CategoryRepo().getAll();
        _reload();
      });

  final _books = BookRepo();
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
    _future = _books.getAll(query: _query, categoryId: _categoryId);
  }

  Future<void> _openDetail(Book b) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => UserBookDetail(bookId: b.id!)),
    );
    if (mounted) setState(_reload);
  }

  @override
  Widget build(BuildContext context) {
    final nama = context.watch<AuthProvider>().user?.nama ?? '';
    return Scaffold(
      appBar: AppBar(title: const Text('Katalog Buku')),
      body: Column(
        children: [
          HeroBanner(
            title: 'Halo, $nama!',
            subtitle: 'Mau baca apa hari ini?',
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
                  itemCount: books.length,
                  itemBuilder: (context, i) {
                    final b = books[i];
                    return Card(
                      margin: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 6),
                      child: ListTile(
                        leading: BookCover(title: b.judul),
                        title: Text(b.judul),
                        subtitle: Text('${b.penulis} • ${b.kategori}'),
                        trailing: Chip(
                          label: Text(b.tersedia ? 'Stok ${b.stok}' : 'Habis'),
                          backgroundColor: b.tersedia
                              ? Colors.green.shade100
                              : Colors.red.shade100,
                          visualDensity: VisualDensity.compact,
                        ),
                        onTap: () => _openDetail(b),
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
