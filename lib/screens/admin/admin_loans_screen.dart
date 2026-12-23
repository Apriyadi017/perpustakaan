import 'package:flutter/material.dart';
import '../../models/loan.dart';
import '../../repositories/loan_repo.dart';
import '../../utils/ui.dart';
import '../../widgets/loan_tile.dart';
import '../../utils/realtime.dart';

/// Semua peminjaman (admin): filter status dan tandai dikembalikan.
class AdminLoansScreen extends StatefulWidget {
  const AdminLoansScreen({super.key});

  @override
  State<AdminLoansScreen> createState() => _AdminLoansScreenState();
}

class _AdminLoansScreenState extends State<AdminLoansScreen>
    with RealtimeReload<AdminLoansScreen> {
  @override
  List<String> get watched => const ['loans', 'books', 'users'];

  @override
  void onDataChanged() => setState(_reload);

  final _repo = LoanRepo();
  late Future<List<Loan>> _future;
  String _filter = 'semua';

  static const _filters = {
    'semua': 'Semua',
    'aktif': 'Dipinjam',
    'terlambat': 'Terlambat',
    'selesai': 'Selesai',
  };

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    _future = _repo.getAll(filter: _filter);
  }

  Future<void> _return(Loan loan) async {
    final ok = await confirmDialog(context,
        title: 'Tandai dikembalikan?',
        message:
            '"${loan.judul}" dari ${loan.namaPeminjam} akan ditandai sudah dikembalikan.',
        okLabel: 'Ya, kembalikan');
    if (!ok || !mounted) return;
    final err = await _repo.returnLoan(loan.id);
    if (!mounted) return;
    showSnack(context, err ?? 'Peminjaman diselesaikan');
    setState(_reload);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Peminjaman')),
      body: Column(
        children: [
          SizedBox(
            height: 52,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              children: _filters.entries
                  .map((e) => Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: ChoiceChip(
                          label: Text(e.value),
                          selected: _filter == e.key,
                          onSelected: (_) => setState(() {
                            _filter = e.key;
                            _reload();
                          }),
                        ),
                      ))
                  .toList(),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Loan>>(
              future: _future,
              builder: (context, snap) {
                if (!snap.hasData && !snap.hasError) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snap.hasError) {
                  return Center(child: Text('Error: ${snap.error}'));
                }
                final loans = snap.data ?? [];
                if (loans.isEmpty) {
                  return const Center(child: Text('Tidak ada data'));
                }
                return ListView.builder(
                  padding: const EdgeInsets.only(bottom: 16),
                  itemCount: loans.length,
                  itemBuilder: (context, i) => LoanTile(
                    loan: loans[i],
                    showBorrower: true,
                    actionLabel: 'Tandai dikembalikan',
                    onAction: () => _return(loans[i]),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
