import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/loan.dart';
import '../../providers/auth_provider.dart';
import '../../repositories/loan_repo.dart';
import '../../utils/ui.dart';
import '../../widgets/loan_tile.dart';
import '../../utils/realtime.dart';

/// Pinjaman milik user: tab "Sedang Dipinjam" dan "Riwayat".
class MyLoansScreen extends StatefulWidget {
  const MyLoansScreen({super.key});

  @override
  State<MyLoansScreen> createState() => _MyLoansScreenState();
}

class _MyLoansScreenState extends State<MyLoansScreen>
    with RealtimeReload<MyLoansScreen> {
  @override
  List<String> get watched => const ['loans', 'books'];

  @override
  void onDataChanged() => setState(_reload);

  final _repo = LoanRepo();
  late Future<List<Loan>> _future;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    final userId = context.read<AuthProvider>().user!.id;
    _future = _repo.getByUser(userId);
  }

  Future<void> _return(Loan loan) async {
    final ok = await confirmDialog(context,
        title: 'Kembalikan buku?',
        message: '"${loan.judul}" akan ditandai sudah dikembalikan.',
        okLabel: 'Kembalikan');
    if (!ok || !mounted) return;
    final err = await _repo.returnLoan(loan.id);
    if (!mounted) return;
    showSnack(context, err ?? 'Buku berhasil dikembalikan');
    setState(_reload);
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Pinjaman Saya'),
          bottom: const TabBar(
            tabs: [Tab(text: 'Sedang Dipinjam'), Tab(text: 'Riwayat')],
          ),
        ),
        body: FutureBuilder<List<Loan>>(
          future: _future,
          builder: (context, snap) {
            if (!snap.hasData && !snap.hasError) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snap.hasError) {
              return Center(child: Text('Error: ${snap.error}'));
            }
            final all = snap.data ?? [];
            final aktif = all.where((l) => l.aktif).toList();
            final riwayat = all.where((l) => !l.aktif).toList();
            return TabBarView(
              children: [
                _list(aktif, 'Belum ada buku yang dipinjam', canReturn: true),
                _list(riwayat, 'Belum ada riwayat peminjaman'),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _list(List<Loan> items, String emptyText, {bool canReturn = false}) {
    if (items.isEmpty) return Center(child: Text(emptyText));
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: items.length,
      itemBuilder: (context, i) => LoanTile(
        loan: items[i],
        actionLabel: canReturn ? 'Kembalikan' : null,
        onAction: canReturn ? () => _return(items[i]) : null,
      ),
    );
  }
}
