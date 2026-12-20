# Daftar Periksa Sebelum Mengajukan

## Berkas aplikasi
- [ ] flutter test lulus (9 tes)
- [ ] flutter build apk --release berhasil
- [ ] Tanda tangan terverifikasi dengan apksigner (sertifikat bukan Android Debug)
- [ ] Izin APK diperiksa dengan aapt2 dump permissions (harapan: tidak ada izin)
- [ ] APK diinstal bersih di ponsel dan alur utama dicoba: daftar, grup, anggota, pengeluaran, utang, laporan
- [ ] Nomor versi sesuai (1.0.0, kode 1)

## Keamanan repositori
- [ ] android/key.properties tidak masuk git
- [ ] Berkas .jks tidak masuk git
- [ ] local.properties tidak masuk git
- [ ] git ls-files diperiksa dan tidak ada kata sandi atau token

## Bahan formulir
- [ ] Ikon 512x512
- [ ] Screenshot asli dari ponsel
- [ ] Deskripsi singkat dan panjang (docs/store-listing.md)
- [ ] Kebijakan privasi sudah online dan tautannya bisa dibuka tanpa login
- [ ] Email kontak sudah diisi pada kebijakan privasi dan formulir
- [ ] Tautan GitHub publik

## Akun dan keamanan
- [ ] Akun marketplace dibuat dan emailnya diverifikasi
- [ ] Keystore dan kata sandi dicadangkan di tempat aman

## Bukti untuk laporan Tugas 6
- [ ] Screenshot proses build dan hasil verifikasi tanda tangan
- [ ] Screenshot formulir pengajuan dan status pengajuan
- [ ] Tautan aplikasi bila sudah tayang
- [ ] Video demonstrasi diunggah ke YouTube dan tautannya dicatat

## Perintah verifikasi

Ganti NOMOR dengan versi build-tools (di komputer ini 36.0.0).

```
C:\Users\npxny\AppData\Local\Android\sdk\build-tools\NOMOR\apksigner.bat verify --print-certs build\app\outputs\flutter-apk\app-release.apk
C:\Users\npxny\AppData\Local\Android\sdk\build-tools\NOMOR\aapt2.exe dump permissions build\app\outputs\flutter-apk\app-release.apk
```
