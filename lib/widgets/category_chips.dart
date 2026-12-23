import 'package:flutter/material.dart';
import '../models/category.dart';

/// Baris chip kategori yang bisa digulir. `selectedId == null` berarti "Semua".
class CategoryChips extends StatelessWidget {
  final Future<List<Category>> future;
  final int? selectedId;
  final ValueChanged<int?> onSelected;

  const CategoryChips({
    super.key,
    required this.future,
    required this.selectedId,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Category>>(
      future: future,
      builder: (context, snap) {
        final cats = snap.data ?? const <Category>[];
        return SizedBox(
          height: 48,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            children: [
              _chip('Semua', null),
              ...cats.map((c) => _chip(c.nama, c.id)),
            ],
          ),
        );
      },
    );
  }

  Widget _chip(String label, int? id) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: ChoiceChip(
        label: Text(label),
        selected: selectedId == id,
        onSelected: (_) => onSelected(id),
      ),
    );
  }
}
