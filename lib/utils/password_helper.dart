import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';

/// Password tidak pernah disimpan sebagai teks biasa,
/// hanya hash SHA-256 dari (salt + password).
class PasswordHelper {
  static String generateSalt([int length = 16]) {
    final rnd = Random.secure();
    final bytes = List<int>.generate(length, (_) => rnd.nextInt(256));
    return base64UrlEncode(bytes);
  }

  static String hash(String password, String salt) {
    return sha256.convert(utf8.encode('$salt$password')).toString();
  }

  /// Password sementara acak (tanpa huruf/angka yang mirip: 0 O 1 l I).
  static String generateTemp([int length = 8]) {
    const chars = 'abcdefghjkmnpqrstuvwxyz23456789';
    final rnd = Random.secure();
    return List.generate(length, (_) => chars[rnd.nextInt(chars.length)]).join();
  }

  static bool verify(String password, String salt, String hashed) {
    return hash(password, salt) == hashed;
  }
}
