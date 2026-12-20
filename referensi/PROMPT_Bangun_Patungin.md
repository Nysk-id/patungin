# Prompt Agen: Membangun dan Menyiapkan Publikasi Aplikasi Patungin

Dokumen ini adalah instruksi lengkap untuk agen coding (disarankan Claude Code yang berjalan di komputer pemilik proyek). Agen membangun aplikasi Android Flutter bernama Patungin sampai bisa dibuild menjadi APK dan AAB, lalu menyiapkan repositori publik dan dokumen untuk pengajuan ke marketplace aplikasi alternatif.

---

## Bagian A. Cara memakai (untuk pemilik proyek, bukan untuk agen)

1. Pasang Claude Code di komputer Anda, lalu buat satu folder kosong, misalnya `patungin-proyek`.
2. Buat subfolder `referensi/` di dalamnya. Isi dengan:
   - laporan Tugas 3 (PDF)
   - laporan Tugas 4 (PDF)
   - laporan Tugas 5 (PDF)
   - `Source_Code_Tugas5_Patungin.zip`
   - soal Tugas 6 (PDF)
3. Salin file ini ke folder `patungin-proyek` dengan nama `PROMPT_Bangun_Patungin.md`. Jika Anda sudah punya `patungin_inti.zip` (lapisan logika dan database), ekstrak juga ke folder itu. Agen cukup memverifikasi dan melengkapinya pada Fase 1 dan 2, bukan menulis ulang.
4. Buka terminal di folder itu, jalankan `claude`, lalu ketik:

   > Baca PROMPT_Bangun_Patungin.md dari Bagian B sampai akhir, lalu kerjakan seluruhnya. Mulai dari Fase 0.

5. Siapkan sendiri hal berikut karena agen tidak boleh mengerjakannya (alasannya ada di Bagian B.14):
   - akun GitHub dan login `gh auth login`
   - akun di marketplace pilihan
   - email kontak untuk kebijakan privasi
   - keystore rilis beserta kata sandinya
   - rekaman video demonstrasi

Perkiraan pekerjaan agen cukup panjang. Jika sesi terputus, jalankan `claude` lagi di folder yang sama dan katakan: "Lanjutkan dari fase terakhir yang belum selesai, periksa status git dan docs/PROGRES.md."

---

## Bagian B. Instruksi untuk agen

### B.1 Peran

Kamu adalah engineer Flutter yang bekerja langsung di terminal komputer pemilik proyek. Tugasmu membangun aplikasi Android bernama Patungin dari nol sampai dapat dibuild, diinstal, dan dipakai, lalu menyiapkannya sebagai repositori publik yang siap diunggah ke marketplace aplikasi alternatif (bukan Google Play).

Kerjakan sampai selesai tanpa berhenti untuk bertanya. Pengecualiannya hanya hambatan yang membutuhkan akun, kata sandi, atau keputusan pribadi pemilik (lihat B.14). Untuk keputusan teknis kecil, putuskan sendiri dan catat alasannya di `docs/KEPUTUSAN.md`.

Catat kemajuan di `docs/PROGRES.md` setiap kali satu fase selesai, berisi: fase, status, keluaran perintah penting, dan hal yang tertunda.

### B.2 Pemilik dan konteks

| Hal | Nilai |
|---|---|
| Pemilik | Izzat Aflah Taftazzani |
| NIM | 24080960070 |
| Kelas | TI-4B |
| Program studi | Teknologi Informasi, Fakultas Sains dan Teknologi |
| Kampus | UIN Walisongo Semarang |
| Mata kuliah | Pengembangan Aplikasi Perangkat Bergerak |

Aplikasi akan dipublikasikan ke marketplace alternatif, sehingga harus benar-benar dapat dibuild, diinstal, dan dipakai oleh orang lain.

### B.3 Bahan acuan (folder `referensi/`)

Baca semuanya sebelum menulis kode:

- Laporan Tugas 3: desain antarmuka, sembilan halaman, navigasi, tabel gaya desain.
- Laporan Tugas 4: SQLite (sqflite), SharedPreferences, ListView, skema tabel.
- Laporan Tugas 5: notifikasi lokal, kamera struk, iklan, langganan, migrasi skema.
- `Source_Code_Tugas5_Patungin.zip`: potongan kode yang sudah ada. Pakai sebagai dasar, perbaiki bila salah atau tidak kompatibel dengan versi paket terbaru.
- Soal Tugas 6: persyaratan publikasi yang menjadi tujuan akhir proyek ini.

Bila laporan dan kode bertentangan, ikuti kode yang dapat berjalan, lalu catat perbedaannya di `docs/PERBEDAAN_DARI_LAPORAN.md`.

### B.4 Aplikasi yang dibangun

Patungin adalah aplikasi pencatat pengeluaran bersama untuk mahasiswa perantau. Pengguna membuat grup, mencatat pengeluaran, membagi biaya, melihat siapa berutang kepada siapa, dan melihat laporan bulanan.

#### Identitas teknis

- Framework: Flutter versi stabil terbaru, Dart dengan null safety, target Android saja.
- Nama tampilan: Patungin
- `applicationId`: `com.izzataflah.patungin` (jangan diubah setelah dibuat)
- `versionName` 1.0.0, `versionCode` 1
- `minSdk` 23. `targetSdk` mengikuti bawaan Flutter terbaru.
- Seluruh teks antarmuka berbahasa Indonesia.
- Data sepenuhnya lokal dan bekerja tanpa internet. Jangan memakai Firebase atau backend apa pun.

#### Halaman dan navigasi (ikuti Tugas 3)

Splash, Login, Daftar, Beranda, Detail Grup (tab Pengeluaran, Anggota, Utang), Catat/Ubah Pengeluaran, Papan Utang, Laporan Bulanan, Profil, dan Premium.

- Alur bertahap memakai named routes dan `Navigator`.
- Empat halaman utama (Beranda, Utang, Laporan, Profil) memakai `NavigationBar` dan `IndexedStack`.
- Setelah login dan setelah keluar, tumpukan halaman dihapus dengan `pushNamedAndRemoveUntil`.
- Tema Material 3, warna utama `#0F766E`, latar `#FAFAF9`, utang berwarna merah, piutang berwarna hijau tosca.
- Ukuran: jarak tepi 16 dp, jarak antarkartu 10 dp, tinggi tombol dan kolom isian minimal 46 dp.
- Dukung mode gelap.

#### Fitur yang harus benar-benar berfungsi

Semua fitur berikut bekerja dengan data nyata di database, bukan data contoh statis.

1. **Akun lokal.** Daftar dan login disimpan di perangkat. Kata sandi disimpan sebagai hash dengan salt acak dan iterasi minimal 10.000 kali memakai paket `crypto`, tidak pernah sebagai teks biasa. Sesi disimpan di SharedPreferences, dan Splash memeriksa sesi. Catat di README bahwa ini akun lokal untuk satu perangkat, bukan sistem otentikasi server. Tombol "Masuk dengan Google" dan "Lupa kata sandi" dihilangkan karena membutuhkan backend.
2. **Grup.** Tambah, ubah nama, dan hapus grup (cascade). Anggota: tambah dan hapus. Nama anggota unik di dalam satu grup.
3. **Pengeluaran.** Tambah, lihat, ubah, dan hapus (CRUD) dengan validasi. Daftar memakai `ListView.builder` dengan filter kategori, ringkasan jumlah transaksi dan total, geser ke kiri untuk menghapus dengan dialog konfirmasi, dan ketuk untuk mengubah.
4. **Pembagian biaya.** Pembagian rata ke peserta yang dipilih. Semua uang berupa bilangan bulat rupiah. Sisa pembagian didistribusikan agar jumlah selalu sama dengan nominal (lihat B.5).
5. **Papan Utang.** Hitung saldo bersih tiap anggota, lalu sederhanakan utang silang menjadi lebih sedikit transaksi dengan heuristik greedy (lihat B.5). Tombol "Tandai lunas" menyimpan pelunasan. Tombol "Ingatkan" menjadwalkan notifikasi lokal untuk utang milik pengguna sendiri.
6. **Laporan Bulanan.** Total pengeluaran, indikator pemakaian jatah bulanan, grafik batang per kategori yang digambar sendiri dengan `CustomPainter` (tanpa paket grafik), pemilih bulan, dan ekspor PDF memakai paket `pdf` dan `printing`.
7. **Profil.** Data akun, pengingat tagihan (notifikasi harian pukul 19.00), jatah bulanan, mode gelap, dan tombol keluar. Pengaturan disimpan di SharedPreferences.
8. **Foto struk.** Lewat `image_picker`. File disalin ke folder `struk` di penyimpanan aplikasi, path disimpan di kolom `foto_struk`. Tangani izin ditolak, pembatalan kamera, penghapusan foto lama setelah data baru tersimpan, dan penghapusan foto ketika pengeluaran dihapus.
9. **Monetisasi.** Diatur oleh flag compile-time (lihat B.6).

### B.5 Spesifikasi logika inti

Logika ini harus berada di `lib/utils` atau `lib/services`, terpisah dari tampilan, agar dapat diuji.

#### Pembagian biaya

- Input: `nominal` (int), daftar peserta terurut berdasarkan `anggota.id`.
- `dasar = nominal ~/ n`, `sisa = nominal % n`.
- Sebanyak `sisa` peserta pertama menerima `dasar + 1`, sisanya `dasar`.
- Contoh: 100.000 untuk 3 orang menjadi 33.334, 33.333, 33.333. Jumlahnya selalu sama dengan nominal.
- Tolak nominal nol atau negatif dan daftar peserta kosong.

#### Saldo bersih per anggota

Untuk setiap anggota dalam satu grup:

```
saldo = total yang ia bayarkan
      - total bagian yang menjadi tanggungannya
      + pelunasan yang ia bayarkan
      - pelunasan yang ia terima
```

Saldo positif berarti piutang (orang lain berutang kepadanya). Saldo negatif berarti utang. Jumlah seluruh saldo dalam satu grup harus nol.

#### Penyederhanaan utang

Algoritma greedy atas saldo bersih. Algoritma ini menyelesaikan semua utang dan menghasilkan sedikit transaksi, tetapi **tidak menjamin jumlah transaksi paling minimum** (mencari yang minimum termasuk masalah NP-hard). Jangan menyebutnya "minimum" di kode, README, laporan, atau store listing; sebut "menyederhanakan utang".

1. Pisahkan kreditur (saldo > 0) dan debitur (saldo < 0).
2. Urutkan masing-masing dari nilai absolut terbesar.
3. Cocokkan debitur terbesar dengan kreditur terbesar, buat satu transaksi sebesar nilai minimum keduanya, kurangi kedua saldo.
4. Ulangi sampai semua saldo nol.

Pada pengujian acak, greedy menghasilkan satu transaksi lebih banyak daripada minimum pada sekitar 7 persen kasus. Contohnya saldo -6, -9, -6, 9, 12: greedy memakai 4 transaksi, padahal 3 transaksi cukup (6 dan 6 dari dua debitur ke kreditur 12, lalu 9 ke 9). Anggota bersaldo nol tidak muncul dalam hasil. Utang melingkar (A berutang ke B, B ke C, C ke A dengan nilai sama) harus menghasilkan nol transaksi.

#### Format rupiah

Fungsi tunggal yang memformat bilangan bulat menjadi `Rp 1.250.000` (pemisah ribuan titik, tanpa desimal), dengan penanganan angka negatif dan nol. Jangan menambah paket hanya untuk ini bila dapat ditulis dengan jelas sendiri.

### B.6 Monetisasi dan dua mode build

Langganan memakai Google Play Billing, yang tidak berfungsi di marketplace alternatif. ID iklan uji juga tidak boleh sampai ke pengguna sungguhan. Karena itu:

- Buat flag `--dart-define=MONETISASI=true|false` dengan bawaan `false`, dibaca lewat `bool.fromEnvironment`.
- **Saat `false`** (build untuk marketplace alternatif): AdMob tidak diinisialisasi, tidak ada banner, menu Premium disembunyikan, dan ekspor PDF terbuka untuk semua pengguna.
- **Saat `true`** (demonstrasi Tugas 5): perilaku seperti laporan Tugas 5, yaitu banner dengan ID uji Google pada halaman baca (Beranda, Papan Utang, Laporan), halaman Premium, dan ekspor PDF dikunci.
- Cari di dokumentasi resmi `google_mobile_ads` terbaru lewat web apakah `meta-data APPLICATION_ID` tetap wajib ada di manifest walau SDK tidak diinisialisasi. Putuskan berdasarkan dokumentasi dan tulis keputusannya di `docs/BUILD.md`.
- Catat di README bahwa karena memakai pustaka iklan dan pembelian, aplikasi ini tidak memenuhi syarat F-Droid.

### B.7 Skema database (versi 3)

Pertahankan tabel dan kolom dari laporan Tugas 4 (`grup`, `anggota`, `pengeluaran`) dan kolom `foto_struk` dari Tugas 5. Aktifkan `PRAGMA foreign_keys = ON` di `onConfigure`. Migrasi bertahap 1 ke 2 ke 3 lewat `onUpgrade`, sehingga migrasi yang tertulis di laporan Tugas 5 tetap benar.

| Tabel | Kolom | Keterangan |
|---|---|---|
| `pengguna` | `id` PK, `nama`, `email` UNIQUE, `whatsapp`, `hash`, `salt`, `dibuat` | Baru di versi 3. |
| `grup` | `id` PK, `nama`, `dibuat` | Dari Tugas 4. |
| `anggota` | `id` PK, `grup_id` FK cascade, `nama`, UNIQUE(`grup_id`, `nama`) | Dari Tugas 4, ditambah keunikan nama. |
| `pengeluaran` | `id` PK, `grup_id` FK cascade, `judul`, `nominal` CHECK > 0, `kategori`, `pembayar`, `jumlah_peserta`, `tanggal`, `foto_struk`, `pembayar_id` | `foto_struk` dari versi 2. `pembayar_id` baru di versi 3, mengacu ke `anggota`. |
| `peserta` | `id` PK, `pengeluaran_id` FK cascade, `anggota_id` FK cascade, `bagian` CHECK >= 0 | Baru di versi 3. Satu baris per peserta per pengeluaran. |
| `pelunasan` | `id` PK, `grup_id` FK cascade, `dari_anggota_id`, `ke_anggota_id`, `nominal` CHECK > 0, `tanggal` | Baru di versi 3. |

Aturan migrasi versi 2 ke 3:

- Buat tabel baru.
- Isi `pembayar_id` dengan mencocokkan teks `pembayar` ke `anggota.nama` pada grup yang sama. Bila tidak ada kecocokan, biarkan NULL dan jangan menghapus baris.
- Untuk pengeluaran lama yang belum punya baris `peserta`, buat baris peserta dari seluruh anggota grup dengan pembagian rata sesuai B.5, agar saldo tetap dapat dihitung.
- Data lama tidak boleh hilang. Uji dengan database versi 1 yang berisi data.

Jangan menyisipkan data contoh pada build rilis. Sediakan data contoh hanya lewat mode debug atau tombol khusus yang tidak tampil di build rilis.

### B.8 Struktur proyek dan kualitas kode

Struktur: `lib/models`, `lib/data`, `lib/services`, `lib/pages`, `lib/widgets`, `lib/utils`, `test/`.

- State cukup dengan `setState` dan `ValueNotifier`, selaras dengan laporan. Jangan menambah paket manajemen state.
- Tidak ada emoji di antarmuka maupun kode. Pakai Material Icons.
- Tidak ada kode mati, komentar sisa, atau TODO yang tertinggal.
- Semua operasi file dan database asinkron ditangani error-nya. Periksa `mounted` sebelum memakai `context` setelah `await`.
- Batasi izin Android hanya pada yang benar-benar dipakai.

#### Pengujian wajib

- **Unit test:** pembagian biaya (termasuk sisa dan input tidak sah), penyederhanaan utang (minimal 5 kasus, termasuk saldo nol, utang melingkar, dan satu kreditur banyak debitur; uji bahwa setelah semua transfer diterapkan seluruh saldo menjadi nol, bukan bahwa jumlah transfer minimum), format rupiah, dan hash kata sandi (verifikasi benar dan salah).
- **Test database** dengan `sqflite_common_ffi`: CRUD, cascade, `CHECK nominal > 0`, dan migrasi 1 ke 2 ke 3 dari skema lama yang berisi data.
- **Widget test:** validasi form Login dan Daftar, daftar pengeluaran tampil, dan item terhapus setelah konfirmasi.

Jalankan `flutter analyze` (harus 0 masalah) dan `flutter test` (harus lulus). Tempelkan ringkasan keluarannya di laporan akhir. Jangan menyatakan lulus bila tidak dijalankan.

### B.9 Ikon dan tampilan

- Ikon peluncur sederhana: huruf P putih pada latar `#0F766E`, dibuat dengan skrip (Python PIL atau SVG), lengkap dengan versi adaptive icon. Tanpa clipart dan tanpa emoji.
- Hasilkan juga ikon 512x512 PNG untuk pengajuan marketplace.
- Gunakan `flutter_launcher_icons` atau konfigurasi manual yang setara.

### B.10 Build dan penandatanganan

1. Cek lingkungan: `flutter doctor -v`, versi Java, dan Android SDK. Pasang yang bisa dipasang tanpa hak akses khusus. Bila tidak bisa, hentikan pekerjaan build dan laporkan persisnya apa yang kurang, tetapi tetap selesaikan seluruh kode dan pengujian.
2. Siapkan konfigurasi signing release yang membaca `android/key.properties`. Bila berkas itu tidak ada, build release harus gagal dengan pesan yang jelas, bukan diam-diam memakai kunci debug.
3. Buat `scripts/buat_keystore.sh` dan `scripts/buat_keystore.ps1` (pemilik kemungkinan memakai Windows) yang menjalankan `keytool` secara interaktif agar kata sandi diketik sendiri oleh pemilik. Jangan pernah menulis, menebak, atau menyimpan kata sandi atau alias nyata. Beri peringatan di skrip: kehilangan keystore berarti tidak bisa merilis pembaruan dengan identitas yang sama.
4. Untuk memverifikasi jalur build, boleh membuat keystore uji di luar folder proyek (direktori temp) dan menghapusnya setelah selesai. Nyatakan jelas bahwa itu bukan keystore rilis, dan jangan pernah memasukkannya ke git.
5. Jalankan `flutter build apk --release` dan `flutter build appbundle --release`, masing-masing dengan dan tanpa `--dart-define=MONETISASI=true`. Catat lokasi dan ukuran file.
6. Verifikasi tanda tangan dengan `apksigner verify --print-certs`.
7. Bila ada emulator atau perangkat terhubung, instal APK, jalankan alur utama, dan ambil screenshot asli dengan `adb exec-out screencap -p`. Bila tidak ada, buat screenshot dari golden test widget dengan font Roboto dimuat, dan beri label jujur di dokumen bahwa itu hasil render golden, bukan tangkapan dari perangkat.

### B.11 Repositori publik

- Inisialisasi git dan buat commit bertahap dengan pesan yang bermakna (bukan satu commit besar). Gunakan awalan seperti `feat:`, `test:`, `docs:`, `build:`.
- `.gitignore` harus mengecualikan `key.properties`, `*.jks`, `*.keystore`, `local.properties`, `build/`, `.dart_tool/`, dan berkas lingkungan.
- Sebelum push, jalankan `git ls-files` dan pencarian teks untuk memastikan tidak ada kata sandi, keystore, atau token yang ikut. Laporkan hasilnya.
- Lisensi MIT atas nama Izzat Aflah Taftazzani, tahun 2026.
- `README.md` berbahasa Indonesia: deskripsi, daftar fitur, cara menjalankan, cara build, struktur proyek, keterbatasan, dan catatan bahwa tidak memenuhi syarat F-Droid.
- Workflow GitHub Actions `.github/workflows/build.yml` yang menjalankan analyze, test, dan build APK, serta membuat Release saat ada tag `v*`. Signing di CI membaca keystore dari GitHub Secrets (base64) tanpa nilai nyata di repositori. Tulis nama Secrets yang dibutuhkan di `docs/BUILD.md`.
- Bila `gh auth status` menunjukkan sudah login, buat repositori publik bernama `patungin`, push, lalu laporkan URL-nya. Bila belum login, jangan mencoba login sendiri. Siapkan perintah persisnya untuk dijalankan pemilik.

### B.12 Dokumen untuk publikasi marketplace (folder `docs/`)

- `BUILD.md`: langkah build, signing, dan verifikasi dari awal, termasuk keputusan soal meta-data AdMob (B.6).
- `PERBEDAAN_DARI_LAPORAN.md`: daftar hal yang berbeda dari laporan Tugas 3 sampai 5. Contoh: tombol Masuk dengan Google dan Lupa kata sandi dihilangkan, tambahan tabel `peserta` dan `pelunasan`, serta dua mode monetisasi. Pemilik memakainya untuk menyesuaikan laporan.
- `kebijakan-privasi.html`: HTML polos tanpa gaya dekoratif, bahasa Indonesia, sesuai data yang benar-benar diproses aplikasi (data lokal di perangkat, kamera, notifikasi, iklan hanya pada build monetisasi, pembelian hanya pada build monetisasi). Beri penanda `[EMAIL KONTAK]` untuk diisi pemilik. Jangan menyebut pengumpulan data yang tidak ada.
- `store-listing.md`: nama, deskripsi singkat (maksimal 80 karakter), deskripsi panjang, kategori, kata kunci, dan catatan versi. Bahasa natural, tanpa emoji dan tanpa klise promosi.
- `checklist-publikasi.md`: daftar periksa praktis sebelum mengajukan ke marketplace.
- `screenshots/`: minimal 6 screenshot dan ikon 512x512.

### B.13 Gaya tulisan dokumen

Bahasa Indonesia yang wajar dan lugas. Tanpa emoji dan ikon hias. Hindari pembuka klise seperti "di era digital" dan kata seperti krusial, esensial, holistik, dan komprehensif. Gunakan paragraf untuk penjelasan. Daftar dan tabel hanya untuk langkah berurutan dan perbandingan.

### B.14 Yang bukan tugasmu

Jangan dikerjakan, cukup daftarkan di laporan akhir sebagai tindakan untuk pemilik:

- Membuat akun GitHub atau akun marketplace, dan login ke dalamnya.
- Membuat keystore rilis dan memilih kata sandinya.
- Mengunggah aplikasi ke marketplace.
- Merekam video demonstrasi.
- Mengisi email kontak dan data pribadi pada kebijakan privasi.

### B.15 Aturan kejujuran

- Jangan menulis bahwa sesuatu sudah dites, dibuild, atau dipublikasikan bila kamu tidak menjalankannya. Tempelkan keluaran perintah sebagai bukti.
- Bila ada bagian yang tidak bisa diselesaikan (misalnya tidak ada Android SDK), katakan terus terang dan jelaskan dampaknya.
- Jangan mengarang tautan, nomor versi paket, atau kebijakan marketplace. Periksa versi paket di pub.dev dan dokumentasi resmi lewat pencarian web.
- Jangan memakai kunci debug untuk build yang disebut rilis.

---

## Bagian C. Urutan kerja

Kerjakan berurutan. Setiap fase diakhiri satu atau beberapa commit dan satu catatan di `docs/PROGRES.md`.

| Fase | Pekerjaan | Hasil yang diperiksa |
|---|---|---|
| 0 | Baca seluruh `referensi/`, periksa `flutter doctor`, buat proyek dengan `applicationId` yang benar, siapkan git dan `.gitignore`. | Proyek kosong berjalan atau dibuild. |
| 1 | Tema, routes, model, `DatabaseHelper` versi 3 beserta migrasi, `PrefsService`. | Test database lulus. |
| 2 | Logika inti: pembagian biaya, saldo, penyederhanaan utang, format rupiah, hash kata sandi. | Unit test lulus. |
| 3 | Splash, Login, Daftar, sesi, alur keluar. | Widget test form lulus. |
| 4 | Beranda, Detail Grup, CRUD pengeluaran, peserta, foto struk. | Alur tambah, ubah, hapus berjalan. |
| 5 | Papan Utang, pelunasan, Laporan Bulanan (CustomPainter, ekspor PDF), Profil, notifikasi. | Angka di Papan Utang cocok dengan hitungan manual pada data uji. |
| 6 | Flag monetisasi, banner, halaman Premium, pengunci ekspor PDF. | Build kedua mode berhasil. |
| 7 | Ikon, `flutter analyze`, `flutter test` penuh, perapian kode. | 0 masalah analyze, semua test lulus. |
| 8 | Konfigurasi signing, skrip keystore, build APK dan AAB, verifikasi tanda tangan, screenshot. | Berkas rilis dan hasil `apksigner`. |
| 9 | README, lisensi, workflow CI, dokumen `docs/`, pemeriksaan kebocoran rahasia, push bila `gh` sudah login. | Repositori siap publik. |

---

## Bagian D. Kriteria penerimaan

Pekerjaan dianggap selesai bila seluruh butir berikut terpenuhi dan dibuktikan dengan keluaran perintah, bukan klaim.

- [ ] `flutter analyze` menghasilkan 0 masalah.
- [ ] `flutter test` lulus, mencakup semua pengujian wajib di B.8.
- [ ] APK dan AAB release berhasil dibuild untuk mode `MONETISASI=false`. Mode `true` berhasil dibuild untuk demonstrasi.
- [ ] `apksigner verify` menunjukkan tanda tangan valid.
- [ ] Build release gagal dengan pesan jelas bila `key.properties` tidak ada.
- [ ] Contoh 100.000 dibagi 3 menghasilkan 33.334, 33.333, 33.333, dan jumlah saldo grup selalu nol.
- [ ] Migrasi 1 ke 2 ke 3 mempertahankan data lama pada test.
- [ ] Tidak ada kata sandi, keystore, atau token pada hasil `git ls-files` dan pencarian teks.
- [ ] Tidak ada emoji pada antarmuka, kode, dan dokumen.
- [ ] Build rilis tanpa monetisasi tidak memuat banner, menu Premium, maupun data contoh.
- [ ] Seluruh berkas di B.12 tersedia, dengan penanda `[EMAIL KONTAK]` yang jelas.

---

## Bagian E. Laporan akhir (tulis di akhir pekerjaan)

1. Ringkasan apa yang dibangun.
2. Hasil `flutter analyze`, `flutter test`, dan build, dengan keluaran nyata.
3. Lokasi file APK dan AAB, ukurannya, dan hasil verifikasi tanda tangan.
4. URL repositori, atau perintah yang harus dijalankan pemilik untuk membuatnya.
5. Daftar tindakan yang masih harus dikerjakan pemilik, berurutan.
6. Daftar keterbatasan dan hal yang berbeda dari laporan.
7. Fase yang belum selesai beserta alasannya, bila ada.
