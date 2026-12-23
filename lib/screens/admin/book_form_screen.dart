import 'package:flutter/material.dart';
import '../../models/book.dart';
import '../../models/category.dart';
import '../../repositories/book_repo.dart';
import '../../repositories/category_repo.dart';
import '../../utils/ui.dart';

/// Form tambah / ubah buku. `book == null` berarti tambah baru.
/// Menutup halaman dengan nilai `true` jika data tersimpan.
class BookFormScreen extends StatefulWidget {
  final Book? book;
  const BookFormScreen({super.key, this.book});

  @override
  State<BookFormScreen> createState() => _BookFormScreenState();
}

class _BookFormScreenState extends State<BookFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _judul;
  late final TextEditingController _penulis;
  late final TextEditingController _penerbit;
  late final TextEditingController _tahun;
  late final TextEditingController _stok;
  late final TextEditingController _deskripsi;

  List<Category> _categories = [];
  int? _categoryId;
  bool _loadingCats = true;
  bool _saving = false;

  bool get _isEdit => widget.book != null;

  @override
  void initState() {
    super.initState();
    final b = widget.book;
    _judul = TextEditingController(text: b?.judul ?? '');
    _penulis = TextEditingController(text: b?.penulis ?? '');
    _penerbit = TextEditingController(text: b?.penerbit ?? '');
    _tahun = TextEditingController(text: b == null ? '' : '${b.tahun}');
    _stok = TextEditingController(text: b == null ? '1' : '${b.stok}');
    _deskripsi = TextEditingController(text: b?.deskripsi ?? '');
    _categoryId = b?.categoryId;
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    final cats = await CategoryRepo().getAll();
    if (!mounted) return;
    setState(() {
      _categories = cats;
      _loadingCats = false;
    });
  }

  @override
  void dispose() {
    _judul.dispose();
    _penulis.dispose();
    _penerbit.dispose();
    _tahun.dispose();
    _stok.dispose();
    _deskripsi.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final book = Book(
      id: widget.book?.id,
      judul: _judul.text.trim(),
      penulis: _penulis.text.trim(),
      penerbit: _penerbit.text.trim(),
      tahun: int.parse(_tahun.text.trim()),
      categoryId: _categoryId!,
      stok: int.parse(_stok.text.trim()),
      deskripsi: _deskripsi.text.trim(),
    );
    if (_isEdit) {
      await BookRepo().update(book);
    } else {
      await BookRepo().insert(book);
    }
    if (!mounted) return;
    showSnack(context, _isEdit ? 'Buku diperbarui' : 'Buku ditambahkan');
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final maxYear = DateTime.now().year + 1;
    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Ubah Buku' : 'Tambah Buku')),
      body: _loadingCats
          ? const Center(child: CircularProgressIndicator())
          : _categories.isEmpty
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                        'Belum ada kategori. Tambahkan kategori dulu di Dashboard > Kelola kategori.',
                        textAlign: TextAlign.center),
                  ),
                )
              : Form(
                  key: _formKey,
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      TextFormField(
                        controller: _judul,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(
                            labelText: 'Judul'),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Judul wajib diisi'
                            : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _penulis,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(
                            labelText: 'Penulis'),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Penulis wajib diisi'
                            : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _penerbit,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(
                            labelText: 'Penerbit (opsional)'),
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<int>(
                        initialValue: _categoryId,
                        decoration: const InputDecoration(
                            labelText: 'Kategori'),
                        items: _categories
                            .map((c) => DropdownMenuItem<int>(
                                value: c.id, child: Text(c.nama)))
                            .toList(),
                        onChanged: (v) => _categoryId = v,
                        validator: (v) =>
                            v == null ? 'Pilih kategori' : null,
                      ),
                      const SizedBox(height: 16),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _tahun,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                  labelText: 'Tahun terbit'),
                              validator: (v) {
                                final n = int.tryParse(v?.trim() ?? '');
                                if (n == null) return 'Isi dengan angka';
                                if (n < 1000 || n > maxYear) {
                                  return 'Tahun tidak valid';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: _stok,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                  labelText: 'Stok'),
                              validator: (v) {
                                final n = int.tryParse(v?.trim() ?? '');
                                if (n == null) return 'Isi dengan angka';
                                if (n < 0) return 'Tidak boleh negatif';
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _deskripsi,
                        maxLines: 4,
                        decoration: const InputDecoration(
                            labelText: 'Deskripsi (opsional)',
                            alignLabelWithHint: true),
                      ),
                      const SizedBox(height: 24),
                      FilledButton.icon(
                        onPressed: _saving ? null : _save,
                        icon: const Icon(Icons.save),
                        label: Text(_isEdit ? 'Simpan Perubahan' : 'Simpan'),
                        style: FilledButton.styleFrom(
                            padding:
                                const EdgeInsets.symmetric(vertical: 16)),
                      ),
                    ],
                  ),
                ),
    );
  }
}
