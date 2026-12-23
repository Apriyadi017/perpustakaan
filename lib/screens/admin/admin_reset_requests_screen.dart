import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../models/reset_request.dart';
import '../../repositories/reset_request_repo.dart';
import '../../utils/formatters.dart';
import '../../utils/ui.dart';
import '../../utils/realtime.dart';

/// Daftar permintaan reset password dari pengguna (admin).
class AdminResetRequestsScreen extends StatefulWidget {
  const AdminResetRequestsScreen({super.key});

  @override
  State<AdminResetRequestsScreen> createState() =>
      _AdminResetRequestsScreenState();
}

class _AdminResetRequestsScreenState extends State<AdminResetRequestsScreen>
    with RealtimeReload<AdminResetRequestsScreen> {
  @override
  List<String> get watched => const ['reset_requests', 'users'];

  @override
  void onDataChanged() => setState(_reload);

  final _repo = ResetRequestRepo();
  late Future<List<ResetRequest>> _future;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    _future = _repo.getPending();
  }

  Future<void> _approve(ResetRequest r) async {
    final ok = await confirmDialog(
      context,
      title: 'Setujui reset password?',
      message:
          'Password ${r.nama} (@${r.username}) akan diganti dengan password sementara.',
      okLabel: 'Setujui',
    );
    if (!ok || !mounted) return;
    final temp = await _repo.approve(r.id);
    if (!mounted) return;
    if (temp == null) {
      showSnack(context, 'Permintaan sudah tidak berlaku');
      setState(_reload);
      return;
    }
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text('Password sementara'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Berikan password ini kepada ${r.nama}:'),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(8),
              ),
              child: SelectableText(
                temp,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2,
                    fontFamily: 'monospace'),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Password ini hanya tampil sekali. Minta pengguna segera '
              'menggantinya di menu Profil.',
              style: TextStyle(fontSize: 12),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Clipboard.setData(ClipboardData(text: temp)),
            child: const Text('Salin'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Selesai'),
          ),
        ],
      ),
    );
    if (mounted) setState(_reload);
  }

  Future<void> _reject(ResetRequest r) async {
    final ok = await confirmDialog(
      context,
      title: 'Tolak permintaan?',
      message: 'Permintaan dari ${r.nama} (@${r.username}) akan ditolak.',
      okLabel: 'Tolak',
      danger: true,
    );
    if (!ok || !mounted) return;
    await _repo.reject(r.id);
    if (!mounted) return;
    showSnack(context, 'Permintaan ditolak');
    setState(_reload);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Permintaan Reset Password')),
      body: FutureBuilder<List<ResetRequest>>(
        future: _future,
        builder: (context, snap) {
          if (!snap.hasData && !snap.hasError) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) return Center(child: Text('Error: ${snap.error}'));
          final items = snap.data ?? [];
          if (items.isEmpty) {
            return const Center(child: Text('Tidak ada permintaan'));
          }
          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: items.length,
            itemBuilder: (context, i) {
              final r = items[i];
              return Card(
                margin:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(r.nama ?? '-',
                          style: Theme.of(context).textTheme.titleMedium),
                      Text('@${r.username} • ${formatTanggal(r.createdAt)}'),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton(
                            onPressed: () => _reject(r),
                            child: const Text('Tolak'),
                          ),
                          const SizedBox(width: 8),
                          FilledButton(
                            onPressed: () => _approve(r),
                            child: const Text('Setujui'),
                          ),
                        ],
                      ),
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
