import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/user.dart';
import '../../providers/auth_provider.dart';
import '../../repositories/user_repo.dart';
import '../../utils/formatters.dart';
import '../../utils/ui.dart';
import '../../utils/realtime.dart';

/// Kelola pengguna (admin): tambah, ubah role, hapus.
class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen>
    with RealtimeReload<AdminUsersScreen> {
  @override
  List<String> get watched => const ['users'];

  @override
  void onDataChanged() => setState(_reload);

  final _repo = UserRepo();
  late Future<List<User>> _future;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    _future = _repo.getAll();
  }

  int get _myId => context.read<AuthProvider>().user!.id;

  Future<void> _add() async {
    final data = await showDialog<Map<String, String>>(
      context: context,
      builder: (_) => const _AddUserDialog(),
    );
    if (data == null || !mounted) return;
    if (await _repo.usernameExists(data['username']!)) {
      if (mounted) showSnack(context, 'Username sudah dipakai');
      return;
    }
    await _repo.create(
      nama: data['nama']!,
      username: data['username']!,
      password: data['password']!,
      role: data['role']!,
    );
    if (!mounted) return;
    showSnack(context, 'Pengguna ditambahkan');
    setState(_reload);
  }

  Future<void> _setRole(User u, String role) async {
    final err = await _repo.setRole(u.id, role, actorId: _myId);
    if (!mounted) return;
    showSnack(context, err ?? 'Role ${u.nama} diubah menjadi $role');
    if (err == null) setState(_reload);
  }

  Future<void> _delete(User u) async {
    final ok = await confirmDialog(context,
        title: 'Hapus pengguna?',
        message:
            'Akun "${u.nama}" beserta riwayat peminjamannya akan dihapus permanen.',
        okLabel: 'Hapus',
        danger: true);
    if (!ok || !mounted) return;
    final err = await _repo.delete(u.id, actorId: _myId);
    if (!mounted) return;
    showSnack(context, err ?? 'Pengguna dihapus');
    if (err == null) setState(_reload);
  }

  @override
  Widget build(BuildContext context) {
    final myId = context.watch<AuthProvider>().user?.id;
    return Scaffold(
      appBar: AppBar(title: const Text('Pengguna')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _add,
        icon: const Icon(Icons.person_add),
        label: const Text('Tambah'),
      ),
      body: FutureBuilder<List<User>>(
        future: _future,
        builder: (context, snap) {
          if (!snap.hasData && !snap.hasError) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) return Center(child: Text('Error: ${snap.error}'));
          final users = snap.data ?? [];
          return ListView.builder(
            padding: const EdgeInsets.only(bottom: 88),
            itemCount: users.length,
            itemBuilder: (context, i) {
              final u = users[i];
              final me = u.id == myId;
              return Card(
                margin:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: ListTile(
                  leading: CircleAvatar(
                    child: Text(u.nama.isEmpty ? '?' : u.nama[0].toUpperCase()),
                  ),
                  title: Text(me ? '${u.nama} (Anda)' : u.nama),
                  subtitle: Text(
                      '@${u.username} • bergabung ${formatTanggal(u.createdAt)}'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Chip(
                        label: Text(u.isAdmin ? 'Admin' : 'User'),
                        backgroundColor: u.isAdmin
                            ? Colors.indigo.shade100
                            : Colors.grey.shade200,
                        visualDensity: VisualDensity.compact,
                      ),
                      if (!me)
                        PopupMenuButton<String>(
                          onSelected: (v) {
                            if (v == 'admin') _setRole(u, 'admin');
                            if (v == 'user') _setRole(u, 'user');
                            if (v == 'hapus') _delete(u);
                          },
                          itemBuilder: (_) => [
                            if (!u.isAdmin)
                              const PopupMenuItem(
                                  value: 'admin',
                                  child: Text('Jadikan Admin')),
                            if (u.isAdmin)
                              const PopupMenuItem(
                                  value: 'user',
                                  child: Text('Jadikan User')),
                            const PopupMenuItem(
                                value: 'hapus', child: Text('Hapus')),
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

class _AddUserDialog extends StatefulWidget {
  const _AddUserDialog();

  @override
  State<_AddUserDialog> createState() => _AddUserDialogState();
}

class _AddUserDialogState extends State<_AddUserDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nama = TextEditingController();
  final _username = TextEditingController();
  final _password = TextEditingController();
  String _role = 'user';

  @override
  void dispose() {
    _nama.dispose();
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Tambah Pengguna'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _nama,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'Nama lengkap'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
              ),
              TextFormField(
                controller: _username,
                decoration: const InputDecoration(labelText: 'Username'),
                validator: (v) {
                  final s = v?.trim() ?? '';
                  if (s.length < 4) return 'Minimal 4 karakter';
                  if (s.contains(' ')) return 'Tanpa spasi';
                  return null;
                },
              ),
              TextFormField(
                controller: _password,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Password'),
                validator: (v) =>
                    (v == null || v.length < 6) ? 'Minimal 6 karakter' : null,
              ),
              const SizedBox(height: 16),
              const Text('Role'),
              Wrap(
                spacing: 8,
                children: [
                  ChoiceChip(
                    label: const Text('User'),
                    selected: _role == 'user',
                    onSelected: (_) => setState(() => _role = 'user'),
                  ),
                  ChoiceChip(
                    label: const Text('Admin'),
                    selected: _role == 'admin',
                    onSelected: (_) => setState(() => _role = 'admin'),
                  ),
                ],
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
              Navigator.of(context).pop({
                'nama': _nama.text,
                'username': _username.text,
                'password': _password.text,
                'role': _role,
              });
            }
          },
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}
