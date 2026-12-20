# Progres

Belum ada yang dijalankan: lingkungan penulisan tidak memiliki Flutter SDK.

- Fase 0: belum (folder referensi tidak tersedia, proyek Flutter belum dibuat).
- Fase 1: sebagian (database dan migrasi ditulis; tema, routes, model, PrefsService belum).
- Fase 2: kode dan test ditulis, belum dijalankan.
- Fase 3 sampai 9: belum.

Asumsi: skema versi 1 disusun dari tabel di prompt, belum dicocokkan dengan kode Tugas 4.

## Menjalankan

    flutter create --org com.izzataflah --platforms android patungin
    (salin lib, test, docs ke folder patungin; hapus test/widget_test.dart)
    cd patungin
    flutter pub add crypto sqflite
    flutter pub add --dev sqflite_common_ffi
    flutter analyze
    flutter test
