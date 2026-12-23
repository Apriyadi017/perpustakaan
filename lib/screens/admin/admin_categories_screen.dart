import 'package:flutter/material.dart';
import '../../models/category.dart';
import '../../repositories/category_repo.dart';
import '../../utils/ui.dart';
import '../../utils/realtime.dart';

/// CRUD kategori (admin).
class AdminCategoriesScreen extends StatefulWidget {
  const AdminCategoriesScreen({super.key});

  @override
  State<AdminCategoriesScreen> createState() => _AdminCategoriesScreenState();
}

class _AdminCategoriesScreenState extends State<AdminCategoriesScreen>
    with RealtimeReload<AdminCategoriesScreen> {
  @override
  List<String> get watched => const ['categories', 'books'];

  @override
  void onDataChanged() => setState(_reload);

  final _repo = CategoryRepo();
  late Future<List<Category>> _future;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    _future = _repo.getAll();
  }

  Future<void> _showForm([Category? cat]) async {
    final nama = await showDialog<String>(
      context: context,
      builder: (_) => _CategoryDialog(initial: cat?.nama ?? ''),
    );
    if (nama == null || !mounted) return;
    final err = cat == null
        ? await _repo.add(nama)
        : await _repo.update(cat.id, nama);
    if (!mounted) return;
    showSnack(context, err ?? (cat == null ? 'Kategori ditambahkan' : 'Kategori diperbarui'));
    if (err == null) setState(_reload);
  }

  Future<void> _delete(Category c) async {
    final ok = await confirmDialog(context,
        title: 'Hapus kategori?',
        message: 'Kategori "${c.nama}" akan dihapus.',
        okLabel: 'Hapus',
        danger: true);
    if (!ok || !mounted) return;
    final err = await _repo.delete(c.id);
    if (!mounted) return;
    showSnack(context, err ?? 'Kategori dihapus');
    if (err == null) setState(_reload);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kelola Kategori')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showForm(),
        icon: const Icon(Icons.add),
        label: const Text('Tambah'),
      ),
      body: FutureBuilder<List<Category>>(
        future: _future,
        builder: (context, snap) {
          if (!snap.hasData && !snap.hasError) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) return Center(child: Text('Error: ${snap.error}'));
          final cats = snap.data ?? [];
          if (cats.isEmpty) {
            return const Center(child: Text('Belum ada kategori'));
          }
          return ListView.builder(
            padding: const EdgeInsets.only(bottom: 88),
            itemCount: cats.length,
            itemBuilder: (context, i) {
              final c = cats[i];
              return Card(
                margin:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.category)),
                  title: Text(c.nama),
                  subtitle: Text('${c.jumlah} buku'),
                  trailing: PopupMenuButton<String>(
                    onSelected: (v) {
                      if (v == 'edit') _showForm(c);
                      if (v == 'hapus') _delete(c);
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 'edit', child: Text('Ubah')),
                      PopupMenuItem(value: 'hapus', child: Text('Hapus')),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _CategoryDialog extends StatefulWidget {
  final String initial;
  const _CategoryDialog({required this.initial});

  @override
  State<_CategoryDialog> createState() => _CategoryDialogState();
}

class _CategoryDialogState extends State<_CategoryDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _ctrl =
      TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.initial.isEmpty ? 'Tambah Kategori' : 'Ubah Kategori'),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _ctrl,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(labelText: 'Nama kategori'),
          validator: (v) =>
              (v == null || v.trim().isEmpty) ? 'Nama wajib diisi' : null,
        ),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Batal')),
        FilledButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              Navigator.of(context).pop(_ctrl.text.trim());
            }
          },
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}
