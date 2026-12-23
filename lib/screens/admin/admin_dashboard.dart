import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/loan.dart';
import '../../providers/auth_provider.dart';
import '../../repositories/book_repo.dart';
import '../../repositories/loan_repo.dart';
import '../../repositories/reset_request_repo.dart';
import '../../repositories/user_repo.dart';
import '../../widgets/hero_banner.dart';
import '../../widgets/loan_tile.dart';
import '../shared/profile_screen.dart';
import 'admin_categories_screen.dart';
import 'admin_reset_requests_screen.dart';
import 'db_viewer_screen.dart';
import '../../utils/realtime.dart';

class _DashData {
  final int buku;
  final int pengguna;
  final int aktif;
  final int terlambat;
  final List<Loan> terbaru;
  final int pending;
  const _DashData(this.buku, this.pengguna, this.aktif, this.terlambat,
      this.terbaru, this.pending);
}

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard>
    with RealtimeReload<AdminDashboard> {
  @override
  List<String> get watched => const ['books', 'users', 'loans', 'reset_requests'];

  @override
  void onDataChanged() => setState(() {
        _future = _load();
      });

  late Future<_DashData> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<_DashData> _load() async {
    final loans = LoanRepo();
    return _DashData(
      await BookRepo().count(),
      await UserRepo().count(),
      await loans.countActive(),
      await loans.countOverdue(),
      await loans.getAll(limit: 5),
      await ResetRequestRepo().countPending(),
    );
  }

  Future<void> _refresh() async {
    setState(() {
      _future = _load();
    });
    await _future;
  }

  Future<void> _open(Widget page) async {
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
    if (mounted) _refresh();
  }

  @override
  Widget build(BuildContext context) {
    final nama = context.watch<AuthProvider>().user?.nama ?? '';
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard Admin'),
        actions: [
          IconButton(
            tooltip: 'Profil',
            icon: const Icon(Icons.account_circle),
            onPressed: () => _open(const ProfileScreen()),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: FutureBuilder<_DashData>(
          future: _future,
          builder: (context, snap) {
            if (!snap.hasData && !snap.hasError) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snap.hasError) {
              return Center(child: Text('Error: ${snap.error}'));
            }
            final d = snap.data!;
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                HeroBanner(
                  title: 'Halo, $nama',
                  subtitle: 'Anda masuk sebagai Admin',
                  margin: EdgeInsets.zero,
                ),
                const SizedBox(height: 16),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  childAspectRatio: 1.35,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  children: [
                    _StatCard('Judul buku', d.buku, Icons.menu_book, null),
                    _StatCard('Pengguna', d.pengguna, Icons.people, null),
                    _StatCard(
                        'Sedang dipinjam', d.aktif, Icons.bookmark, null),
                    _StatCard('Terlambat', d.terlambat, Icons.warning_amber,
                        d.terlambat > 0 ? Colors.red.shade700 : null),
                  ],
                ),
                const SizedBox(height: 16),
                Card(
                  child: Column(
                    children: [
                      ListTile(
                        leading: Badge(
                          isLabelVisible: d.pending > 0,
                          label: Text('${d.pending}'),
                          child: const Icon(Icons.lock_reset),
                        ),
                        title: const Text('Permintaan reset password'),
                        subtitle: Text(d.pending > 0
                            ? '${d.pending} menunggu diproses'
                            : 'Tidak ada permintaan'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => _open(const AdminResetRequestsScreen()),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.category),
                        title: const Text('Kelola kategori'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => _open(const AdminCategoriesScreen()),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.storage),
                        title: const Text('Lihat database'),
                        subtitle: const Text('Isi koleksi Firestore'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => _open(const DbViewerScreen()),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Text('Peminjaman terbaru',
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 4),
                if (d.terbaru.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(16),
                    child: Center(child: Text('Belum ada peminjaman')),
                  )
                else
                  ...d.terbaru.map((l) => LoanTile(
                        loan: l,
                        showBorrower: true,
                        margin: const EdgeInsets.symmetric(vertical: 6),
                      )),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final int value;
  final IconData icon;
  final Color? color;
  const _StatCard(this.label, this.value, this.icon, this.color);

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 24, color: color),
            const SizedBox(height: 4),
            Text('$value',
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall
                    ?.copyWith(color: color)),
            Text(label),
          ],
        ),
      ),
    );
  }
}
