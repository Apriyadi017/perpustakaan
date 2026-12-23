# Menyambungkan aplikasi ke Firebase (paket gratis Spark)

1. Buka https://console.firebase.google.com, masuk dengan akun Google, lalu
   **Create a project** (Google Analytics boleh dimatikan).
2. **Build > Firestore Database > Create database**. Pilih lokasi
   `asia-southeast2 (Jakarta)`, lalu mode **production**.
3. Tab **Rules**: ganti isinya dengan isi file `firestore.rules`, klik **Publish**.
4. **Project settings > Your apps > Android**. Package name:
   `com.example.perpustakaan`. Unduh `google-services.json`.
5. Salin 4 nilai dari file itu ke `lib/firebase_options.dart`.
6. Jalankan `flutter run`. Saat pertama dibuka, data contoh dan akun
   `admin` / `admin123` dibuat otomatis.

