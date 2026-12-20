import 'package:flutter_test/flutter_test.dart';
import 'package:patungin/data/database_helper.dart';
import 'package:patungin/utils/logika.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  test('bagi rata', () {
    expect(bagiRata(100000, [1, 2, 3]), {1: 33334, 2: 33333, 3: 33333});
    expect(() => bagiRata(0, [1]), throwsArgumentError);
    expect(() => bagiRata(1, []), throwsArgumentError);
  });

  test('sederhanakan utang', () {
    final kasus = <Map<int, int>>[
      {},
      {1: 0, 2: 0, 3: 0}, // melingkar
      {1: 100, 2: -100},
      {1: 90, 2: -30, 3: -60},
      {1: 50, 2: 50, 3: -100},
      {1: -6, 2: -9, 3: -6, 4: 9, 5: 12},
    ];
    for (final saldo in kasus) {
      final sisa = Map.of(saldo);
      for (final t in sederhanakan(saldo)) {
        expect(t.nominal, greaterThan(0));
        sisa[t.dari] = sisa[t.dari]! + t.nominal;
        sisa[t.ke] = sisa[t.ke]! - t.nominal;
      }
      expect(sisa.values.every((v) => v == 0), isTrue);
    }
    expect(sederhanakan({1: 0, 2: 0}), isEmpty);
    expect(() => sederhanakan({1: 5}), throwsArgumentError);
  });

  test('rupiah', () {
    expect(rupiah(1250000), 'Rp 1.250.000');
    expect(rupiah(-5000), '-Rp 5.000');
    expect(rupiah(0), 'Rp 0');
  });

  test('hash sandi', () {
    final salt = buatSalt();
    final h = hashSandi('rahasia', salt);
    expect(hashSandi('rahasia', salt), h);
    expect(hashSandi('salah', salt), isNot(h));
  });

  test('migrasi 1 ke 3, saldo nol, dan cascade', () async {
    sqfliteFfiInit();
    final f = databaseFactoryFfi;
    final path = '${await f.getDatabasesPath()}/uji.db';
    await f.deleteDatabase(path);
    final lama = await f.openDatabase(path,
        options: OpenDatabaseOptions(
            version: 1, onCreate: (db, _) => DatabaseHelper.buatV1(db)));
    await lama.insert('grup', {'id': 1, 'nama': 'Kos', 'dibuat': '2026-01-01'});
    for (final n in ['A', 'B', 'C']) {
      await lama.insert('anggota', {'grup_id': 1, 'nama': n});
    }
    await lama.insert('pengeluaran', {
      'grup_id': 1, 'judul': 'Listrik', 'nominal': 100000, 'kategori': 'Tagihan',
      'pembayar': 'A', 'jumlah_peserta': 3, 'tanggal': '2026-01-02',
    });
    await lama.close();

    final db = await DatabaseHelper.buka(path, factory: f);
    final saldo = await DatabaseHelper.saldo(db, 1);
    expect(saldo, {1: 66666, 2: -33333, 3: -33333});
    await db.delete('grup');
    expect(await db.query('peserta'), isEmpty);
    await db.close();
  });
}
