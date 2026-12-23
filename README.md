# Perpustakaan

Aplikasi mobile peminjaman buku (Flutter) dengan database online realtime (Cloud Firestore).

## Fitur
- **Anggota:** daftar akun, cari buku, pinjam (maks. 3 buku, 7 hari), kembalikan, riwayat.
- **Admin:** kelola buku, kategori, pengguna, peminjaman, dan permintaan reset password.

## Tampilan
| Login | Katalog | Detail Buku |
|---|---|---|
| <img src="docs/screenshots/login.png" width="220"> | <img src="docs/screenshots/user_home.png" width="220"> | <img src="docs/screenshots/user_detail.png" width="220"> |

| Pinjaman Saya | Dashboard Admin | Peminjaman |
|---|---|---|
| <img src="docs/screenshots/user_loans.png" width="220"> | <img src="docs/screenshots/admin_dashboard.png" width="220"> | <img src="docs/screenshots/admin_loans.png" width="220"> |

## Teknologi
Flutter, Dart, Provider, Firebase Cloud Firestore.

## Struktur
`lib/screens` (tampilan), `lib/providers` (state), `lib/repositories` (logika data),
`lib/database` (akses Firestore), `lib/models`.

## Menjalankan
1. Siapkan proyek Firebase sendiri, ikuti [FIREBASE_SETUP.md](FIREBASE_SETUP.md).
2. `flutter pub get`
3. `flutter run`

Login memakai mekanisme buatan aplikasi (bukan Firebase Authentication), jadi
aturan database bersifat terbuka. Hanya untuk tugas/demo.
