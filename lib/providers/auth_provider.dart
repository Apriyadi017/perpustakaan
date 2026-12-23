import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../database/db_helper.dart';
import '../models/user.dart';
import '../repositories/user_repo.dart';

class AuthProvider extends ChangeNotifier {
  final UserRepo _repo = UserRepo();
  static const _offline = 'Gagal terhubung ke server. Periksa internet Anda.';
  static const _keyUserId = 'firebase_user_id';

  User? _user;
  bool _ready = false;
  String? _initError; // gagal terhubung ke database online
  String? _notice; // pesan untuk ditampilkan di halaman login

  User? get user => _user;
  bool get ready => _ready;
  String? get initError => _initError;
  bool get isLoggedIn => _user != null;
  bool get isAdmin => _user?.isAdmin ?? false;

  /// Dipanggil saat aplikasi dibuka: pulihkan sesi login jika ada.
  Future<void> init() async {
    _ready = false;
    _initError = null;
    notifyListeners();
    try {
      await DbHelper.instance.seed();
      final prefs = await SharedPreferences.getInstance();
      final id = prefs.getInt(_keyUserId);
      if (id != null) {
        _user = await _repo.getById(id);
        if (_user == null) await prefs.remove(_keyUserId);
      }
    } catch (e) {
      _initError = '$e';
    }
    _ready = true;
    notifyListeners();
  }

  /// Mengembalikan pesan error, atau null jika berhasil.
  Future<String?> login(String username, String password) async {
    try {
      final u = await _repo.authenticate(username, password);
      if (u == null) return 'Username atau password salah';
      await _saveSession(u);
      return null;
    } catch (_) {
      return _offline;
    }
  }

  /// Mendaftar sebagai user biasa lalu langsung login.
  Future<String?> register(
      String nama, String username, String password) async {
    try {
      if (await _repo.usernameExists(username)) {
        return 'Username sudah dipakai';
      }
      final u = await _repo.create(
          nama: nama, username: username, password: password, role: 'user');
      await _saveSession(u);
      return null;
    } catch (_) {
      return _offline;
    }
  }

  Future<void> updateNama(String nama) async {
    final u = _user;
    if (u == null) return;
    await _repo.updateNama(u.id, nama);
    _user = await _repo.getById(u.id);
    notifyListeners();
  }

  Future<String?> changePassword(String oldPw, String newPw) async {
    final u = _user;
    if (u == null) return 'Belum login';
    return _repo.changePassword(u.id, oldPw, newPw);
  }

  /// Pesan sekali pakai (mis. "Password berhasil diubah") untuk halaman login.
  String? takeNotice() {
    final n = _notice;
    _notice = null;
    return n;
  }

  Future<void> logout({String? notice}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyUserId);
    _notice = notice;
    _user = null;
    notifyListeners();
  }

  Future<void> _saveSession(User u) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyUserId, u.id);
    _user = u;
    notifyListeners();
  }
}
