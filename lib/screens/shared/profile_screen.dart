import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/formatters.dart';
import '../../utils/ui.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _editNama(BuildContext context) async {
    final auth = context.read<AuthProvider>();
    final ctrl = TextEditingController(text: auth.user?.nama ?? '');
    final formKey = GlobalKey<FormState>();
    final nama = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Ubah Nama'),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: ctrl,
            autofocus: true,
            decoration: const InputDecoration(labelText: 'Nama lengkap'),
            validator: (v) =>
                (v == null || v.trim().isEmpty) ? 'Nama wajib diisi' : null,
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Batal')),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.of(ctx).pop(ctrl.text.trim());
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    if (nama == null || !context.mounted) return;
    await auth.updateNama(nama);
    if (context.mounted) showSnack(context, 'Nama diperbarui');
  }

  Future<void> _changePassword(BuildContext context) async {
    final auth = context.read<AuthProvider>();
    final data = await showDialog<Map<String, String>>(
      context: context,
      builder: (_) => const _PasswordDialog(),
    );
    if (data == null || !context.mounted) return;
    final err = await auth.changePassword(data['old']!, data['new']!);
    if (!context.mounted) return;
    if (err != null) {
      showSnack(context, err);
      return;
    }
    // Berhasil: keluar otomatis agar pengguna masuk lagi dengan password baru.
    Navigator.of(context).popUntil((route) => route.isFirst);
    await auth.logout(
      notice: 'Password berhasil diubah. Silakan masuk dengan password baru.',
    );
  }

  Future<void> _logout(BuildContext context) async {
    final ok = await confirmDialog(context,
        title: 'Keluar?', message: 'Anda akan keluar dari akun ini.',
        okLabel: 'Keluar');
    if (!ok || !context.mounted) return;
    final auth = context.read<AuthProvider>();
    // Tutup halaman yang menumpuk agar halaman login terlihat.
    Navigator.of(context).popUntil((route) => route.isFirst);
    await auth.logout();
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final color = Theme.of(context).colorScheme;
    if (user == null) return const SizedBox.shrink();

    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SizedBox(height: 8),
          Center(
            child: CircleAvatar(
              radius: 44,
              backgroundColor: color.primaryContainer,
              child: Text(
                user.nama.isEmpty ? '?' : user.nama[0].toUpperCase(),
                style: TextStyle(
                    fontSize: 36, color: color.onPrimaryContainer),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(user.nama,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall),
          Text('@${user.username}', textAlign: TextAlign.center),
          const SizedBox(height: 8),
          Center(
            child: Chip(
              avatar: Icon(user.isAdmin ? Icons.shield : Icons.person,
                  size: 18),
              label: Text(user.isAdmin ? 'Admin' : 'Anggota'),
            ),
          ),
          Text('Bergabung ${formatTanggal(user.createdAt)}',
              textAlign: TextAlign.center),
          const SizedBox(height: 24),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.edit),
                  title: const Text('Ubah nama'),
                  onTap: () => _editNama(context),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.lock_reset),
                  title: const Text('Ubah password'),
                  onTap: () => _changePassword(context),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.logout, color: Colors.red.shade700),
                  title: Text('Keluar',
                      style: TextStyle(color: Colors.red.shade700)),
                  onTap: () => _logout(context),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PasswordDialog extends StatefulWidget {
  const _PasswordDialog();

  @override
  State<_PasswordDialog> createState() => _PasswordDialogState();
}

class _PasswordDialogState extends State<_PasswordDialog> {
  final _formKey = GlobalKey<FormState>();
  final _oldCtrl = TextEditingController();
  final _newCtrl = TextEditingController();
  final _new2Ctrl = TextEditingController();

  @override
  void dispose() {
    _oldCtrl.dispose();
    _newCtrl.dispose();
    _new2Ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Ubah Password'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _oldCtrl,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Password lama'),
                validator: (v) =>
                    (v == null || v.isEmpty) ? 'Wajib diisi' : null,
              ),
              TextFormField(
                controller: _newCtrl,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Password baru'),
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Wajib diisi';
                  if (v.length < 6) return 'Minimal 6 karakter';
                  return null;
                },
              ),
              TextFormField(
                controller: _new2Ctrl,
                obscureText: true,
                decoration:
                    const InputDecoration(labelText: 'Ulangi password baru'),
                validator: (v) =>
                    v != _newCtrl.text ? 'Password tidak sama' : null,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Batal')),
        FilledButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              Navigator.of(context)
                  .pop({'old': _oldCtrl.text, 'new': _newCtrl.text});
            }
          },
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}
