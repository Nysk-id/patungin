import 'package:sqflite/sqflite.dart';
import '../utils/logika.dart';

class DatabaseHelper {
  static const versi = 3;

  static Future<Database> buka(String path, {DatabaseFactory? factory}) {
    return (factory ?? databaseFactory).openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: versi,
        onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
        onCreate: (db, _) async {
          await buatV1(db);
          await _naik(db, 1);
        },
        onUpgrade: (db, lama, _) => _naik(db, lama),
      ),
    );
  }

  static Future<void> buatV1(Database db) async {
    await db.execute('CREATE TABLE grup(id INTEGER PRIMARY KEY AUTOINCREMENT, '
        'nama TEXT NOT NULL, dibuat TEXT NOT NULL)');
    await db.execute('CREATE TABLE anggota(id INTEGER PRIMARY KEY AUTOINCREMENT, '
        'grup_id INTEGER NOT NULL REFERENCES grup(id) ON DELETE CASCADE, '
        'nama TEXT NOT NULL)');
    await db.execute('CREATE TABLE pengeluaran(id INTEGER PRIMARY KEY AUTOINCREMENT, '
        'grup_id INTEGER NOT NULL REFERENCES grup(id) ON DELETE CASCADE, '
        'judul TEXT NOT NULL, nominal INTEGER NOT NULL CHECK(nominal > 0), '
        'kategori TEXT NOT NULL, pembayar TEXT NOT NULL, '
        'jumlah_peserta INTEGER NOT NULL, tanggal TEXT NOT NULL)');
  }

  static Future<void> _naik(Database db, int lama) async {
    if (lama < 2) {
      await db.execute('ALTER TABLE pengeluaran ADD COLUMN foto_struk TEXT');
    }
    if (lama < 3) await _keV3(db);
  }

  static Future<void> _keV3(Database db) async {
    await db.execute('CREATE TABLE pengguna(id INTEGER PRIMARY KEY AUTOINCREMENT, '
        'nama TEXT NOT NULL, email TEXT NOT NULL UNIQUE, whatsapp TEXT, '
        'hash TEXT NOT NULL, salt TEXT NOT NULL, dibuat TEXT NOT NULL)');
    await db.execute('CREATE TABLE peserta(id INTEGER PRIMARY KEY AUTOINCREMENT, '
        'pengeluaran_id INTEGER NOT NULL REFERENCES pengeluaran(id) ON DELETE CASCADE, '
        'anggota_id INTEGER NOT NULL REFERENCES anggota(id) ON DELETE CASCADE, '
        'bagian INTEGER NOT NULL CHECK(bagian >= 0))');
    await db.execute('CREATE TABLE pelunasan(id INTEGER PRIMARY KEY AUTOINCREMENT, '
        'grup_id INTEGER NOT NULL REFERENCES grup(id) ON DELETE CASCADE, '
        'dari_anggota_id INTEGER NOT NULL, ke_anggota_id INTEGER NOT NULL, '
        'nominal INTEGER NOT NULL CHECK(nominal > 0), tanggal TEXT NOT NULL)');
    // Nama ganda pada data lama diberi akhiran id agar indeks unik bisa dibuat.
    await db.execute("UPDATE anggota SET nama = nama || ' (' || id || ')' "
        'WHERE id NOT IN (SELECT MIN(id) FROM anggota GROUP BY grup_id, nama)');
    await db.execute('CREATE UNIQUE INDEX anggota_unik ON anggota(grup_id, nama)');
    await db.execute('ALTER TABLE pengeluaran ADD COLUMN pembayar_id INTEGER '
        'REFERENCES anggota(id)');
    await db.execute('UPDATE pengeluaran SET pembayar_id = (SELECT id FROM anggota a '
        'WHERE a.grup_id = pengeluaran.grup_id AND a.nama = pengeluaran.pembayar)');
    for (final p in await db.query('pengeluaran')) {
      final anggota = await db.query('anggota',
          where: 'grup_id = ?', whereArgs: [p['grup_id']], orderBy: 'id');
      if (anggota.isEmpty) continue;
      final bagian = bagiRata(
          p['nominal'] as int, [for (final a in anggota) a['id'] as int]);
      for (final e in bagian.entries) {
        await db.insert('peserta',
            {'pengeluaran_id': p['id'], 'anggota_id': e.key, 'bagian': e.value});
      }
    }
  }

  /// Pengeluaran tanpa pembayar yang dikenali dilewati agar jumlah saldo tetap nol.
  static Future<Map<int, int>> saldo(Database db, int grupId) async {
    final rows = await db.rawQuery('''
      SELECT anggota_id AS id, SUM(n) AS s FROM (
        SELECT pembayar_id AS anggota_id, nominal AS n FROM pengeluaran
          WHERE grup_id = ?1 AND pembayar_id IS NOT NULL
        UNION ALL
        SELECT s.anggota_id, -s.bagian FROM peserta s
          JOIN pengeluaran p ON p.id = s.pengeluaran_id
          WHERE p.grup_id = ?1 AND p.pembayar_id IS NOT NULL
        UNION ALL
        SELECT dari_anggota_id, nominal FROM pelunasan WHERE grup_id = ?1
        UNION ALL
        SELECT ke_anggota_id, -nominal FROM pelunasan WHERE grup_id = ?1
      ) GROUP BY anggota_id''', [grupId]);
    return {for (final r in rows) r['id'] as int: r['s'] as int};
  }
}
