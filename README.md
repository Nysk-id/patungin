# Patungin

Patungin adalah aplikasi Android untuk mencatat pengeluaran bersama dan melihat siapa berutang kepada siapa. Aplikasi ini dibuat untuk mahasiswa perantau yang berbagi biaya kos, listrik, makan, atau perjalanan. Seluruh data tersimpan di perangkat dan aplikasi berjalan tanpa internet.

Proyek ini dikerjakan sebagai tugas mata kuliah Pengembangan Aplikasi Perangkat Bergerak, Teknologi Informasi, UIN Walisongo Semarang.

Pembuat: Izzat Aflah Taftazzani (NIM 24080960070, TI-4B)

## Fitur

- Daftar dan masuk dengan akun lokal. Kata sandi disimpan sebagai hash PBKDF2 dengan salt acak.
- Membuat grup dan menambah anggota.
- Mencatat, mengubah, dan menghapus pengeluaran. Biaya dibagi rata ke peserta yang dipilih. Sisa pembagian rupiah dibagikan satu per satu ke peserta pertama sehingga jumlahnya selalu pas.
- Papan Utang: menghitung saldo setiap anggota, menyederhanakan utang silang menjadi beberapa transfer, dan menandai pelunasan.
- Laporan bulanan berisi total pengeluaran dan rincian per kategori.

## Teknologi

- Flutter dan Dart, target Android
- SQLite (paket `sqflite`) dengan skema versi 3 dan migrasi dari versi 1 dan 2
- SharedPreferences untuk sesi login
- Paket `crypto` untuk hash kata sandi

## Menjalankan

Prasyarat: Flutter SDK, Android SDK, dan perangkat Android atau emulator.

```
flutter pub get
flutter run
```

## Pengujian

```
flutter analyze
flutter test
```

Tes mencakup pembagian biaya, penyederhanaan utang, hash kata sandi, migrasi database, serta alur akun, pengeluaran, saldo, dan laporan.

## Build rilis

1. Buat keystore dengan `scripts/buat_keystore.ps1` (Windows PowerShell). Skrip ini membuat `android/key.properties`, yang tidak boleh dimasukkan ke git.
2. Jalankan `flutter build apk --release`.
3. Hasilnya ada di `build/app/outputs/flutter-apk/app-release.apk`.

Jika `android/key.properties` tidak ada, build rilis sengaja gagal agar tidak memakai kunci debug.

## Struktur

```
lib/data/     akses database dan repositori data
lib/utils/    logika hitung: pembagian biaya, saldo, penyederhanaan utang, format rupiah, hash
lib/ui/       layar aplikasi
test/         tes otomatis
docs/         kebijakan privasi dan dokumen publikasi
```

## Keterbatasan

- Akun hanya berlaku di satu perangkat. Tidak ada sinkronisasi antarperangkat dan tidak ada reset kata sandi, karena tidak ada server.
- Penyederhanaan utang memakai heuristik greedy. Hasilnya melunasi semua utang dengan sedikit transfer, tetapi tidak dijamin yang paling sedikit.
- Hanya Android.

## Lisensi

MIT. Lihat berkas `LICENSE`.
