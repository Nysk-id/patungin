import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

import '../utils/logika.dart';
import 'database_helper.dart';

class Pengguna {
  const Pengguna({
    required this.id,
    required this.nama,
    required this.email,
    this.whatsapp,
    required this.dibuat,
  });

  final int id;
  final String nama;
  final String email;
  final String? whatsapp;
  final String dibuat;

  factory Pengguna.fromMap(Map<String, Object?> m) {
    return Pengguna(
      id: m['id'] as int,
      nama: m['nama'] as String,
      email: m['email'] as String,
      whatsapp: m['whatsapp'] as String?,
      dibuat: m['dibuat'] as String,
    );
  }
}

class GrupRingkasan {
  const GrupRingkasan({
    required this.id,
    required this.nama,
    required this.dibuat,
    required this.jumlahAnggota,
    required this.jumlahPengeluaran,
    required this.totalPengeluaran,
  });

  final int id;
  final String nama;
  final String dibuat;
  final int jumlahAnggota;
  final int jumlahPengeluaran;
  final int totalPengeluaran;
}

class Anggota {
  const Anggota({
    required this.id,
    required this.grupId,
    required this.nama,
  });

  final int id;
  final int grupId;
  final String nama;

  factory Anggota.fromMap(Map<String, Object?> m) {
    return Anggota(
      id: m['id'] as int,
      grupId: m['grup_id'] as int,
      nama: m['nama'] as String,
    );
  }
}

class Pengeluaran {
  const Pengeluaran({
    required this.id,
    required this.grupId,
    required this.judul,
    required this.nominal,
    required this.kategori,
    required this.pembayar,
    required this.pembayarId,
    required this.jumlahPeserta,
    required this.tanggal,
    required this.pesertaIds,
  });

  final int id;
  final int grupId;
  final String judul;
  final int nominal;
  final String kategori;
  final String pembayar;
  final int? pembayarId;
  final int jumlahPeserta;
  final String tanggal;
  final List<int> pesertaIds;
}

class PelunasanItem {
  const PelunasanItem({
    required this.id,
    required this.dariNama,
    required this.keNama,
    required this.nominal,
    required this.tanggal,
  });

  final int id;
  final String dariNama;
  final String keNama;
  final int nominal;
  final String tanggal;
}

class KategoriTotal {
  const KategoriTotal({
    required this.kategori,
    required this.total,
    required this.jumlahTransaksi,
  });

  final String kategori;
  final int total;
  final int jumlahTransaksi;
}

class LaporanBulanan {
  const LaporanBulanan({
    required this.tahunBulan,
    required this.total,
    required this.perKategori,
  });

  final String tahunBulan;
  final int total;
  final List<KategoriTotal> perKategori;
}

class PatunginRepo {
  PatunginRepo(this.db, this.prefs);

  static const kunciSesiPengguna = 'pengguna_id';
  static const daftarKategori = <String>[
    'Makanan',
    'Transportasi',
    'Kos & Tagihan',
    'Hiburan',
    'Kuliah',
    'Lainnya',
  ];

  final Database db;
  final SharedPreferences prefs;

  static Future<PatunginRepo> bukaDefault() async {
    final dbDir = await getDatabasesPath();
    final dbPath = p.join(dbDir, 'patungin.db');
    final db = await DatabaseHelper.buka(dbPath);
    final prefs = await SharedPreferences.getInstance();
    return PatunginRepo(db, prefs);
  }

  static String tanggalHariIni() {
    final now = DateTime.now();
    final y = now.year.toString().padLeft(4, '0');
    final m = now.month.toString().padLeft(2, '0');
    final d = now.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  static String bulanHariIni() {
    final now = DateTime.now();
    final y = now.year.toString().padLeft(4, '0');
    final m = now.month.toString().padLeft(2, '0');
    return '$y-$m';
  }

  Future<Pengguna?> penggunaAktif() async {
    final id = prefs.getInt(kunciSesiPengguna);
    if (id == null) return null;
    final rows = await db.query(
      'pengguna',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) {
      await prefs.remove(kunciSesiPengguna);
      return null;
    }
    return Pengguna.fromMap(rows.first);
  }

  Future<Pengguna> daftar({
    required String nama,
    required String email,
    String? whatsapp,
    required String sandi,
  }) async {
    final namaBersih = nama.trim();
    final emailBersih = email.trim().toLowerCase();
    final waBersih = whatsapp?.trim();
    if (namaBersih.isEmpty) {
      throw const FormatException('Nama wajib diisi.');
    }
    if (emailBersih.isEmpty || !emailBersih.contains('@')) {
      throw const FormatException('Email tidak valid.');
    }
    if (sandi.length < 6) {
      throw const FormatException('Kata sandi minimal 6 karakter.');
    }

    final existing = await db.query(
      'pengguna',
      columns: ['id'],
      where: 'LOWER(email) = ?',
      whereArgs: [emailBersih],
      limit: 1,
    );
    if (existing.isNotEmpty) {
      throw const FormatException('Email sudah terdaftar.');
    }

    final salt = buatSalt();
    final hash = hashSandi(sandi, salt);
    final dibuat = tanggalHariIni();
    final id = await db.insert('pengguna', {
      'nama': namaBersih,
      'email': emailBersih,
      'whatsapp': (waBersih == null || waBersih.isEmpty) ? null : waBersih,
      'hash': hash,
      'salt': salt,
      'dibuat': dibuat,
    });
    await prefs.setInt(kunciSesiPengguna, id);
    return Pengguna(
      id: id,
      nama: namaBersih,
      email: emailBersih,
      whatsapp: (waBersih == null || waBersih.isEmpty) ? null : waBersih,
      dibuat: dibuat,
    );
  }

  Future<Pengguna> masuk({
    required String email,
    required String sandi,
  }) async {
    final emailBersih = email.trim().toLowerCase();
    if (emailBersih.isEmpty || sandi.isEmpty) {
      throw const FormatException('Email dan kata sandi wajib diisi.');
    }
    final rows = await db.query(
      'pengguna',
      where: 'LOWER(email) = ?',
      whereArgs: [emailBersih],
      limit: 1,
    );
    if (rows.isEmpty) {
      throw const FormatException('Email atau kata sandi salah.');
    }
    final row = rows.first;
    final salt = row['salt'] as String;
    final hashTersimpan = row['hash'] as String;
    if (hashSandi(sandi, salt) != hashTersimpan) {
      throw const FormatException('Email atau kata sandi salah.');
    }
    final pengguna = Pengguna.fromMap(row);
    await prefs.setInt(kunciSesiPengguna, pengguna.id);
    return pengguna;
  }

  Future<void> keluar() async {
    await prefs.remove(kunciSesiPengguna);
  }

  Future<List<GrupRingkasan>> daftarGrup() async {
    final rows = await db.rawQuery('''
      SELECT
        g.id,
        g.nama,
        g.dibuat,
        (SELECT COUNT(*) FROM anggota a WHERE a.grup_id = g.id) AS jumlah_anggota,
        (SELECT COUNT(*) FROM pengeluaran p WHERE p.grup_id = g.id) AS jumlah_pengeluaran,
        COALESCE((SELECT SUM(p.nominal) FROM pengeluaran p WHERE p.grup_id = g.id), 0) AS total_pengeluaran
      FROM grup g
      ORDER BY g.id DESC
    ''');
    return [
      for (final r in rows)
        GrupRingkasan(
          id: r['id'] as int,
          nama: r['nama'] as String,
          dibuat: r['dibuat'] as String,
          jumlahAnggota: r['jumlah_anggota'] as int,
          jumlahPengeluaran: r['jumlah_pengeluaran'] as int,
          totalPengeluaran: r['total_pengeluaran'] as int,
        ),
    ];
  }

  Future<int> tambahGrup(String nama, {String? anggotaAwal}) async {
    final namaBersih = nama.trim();
    if (namaBersih.isEmpty) {
      throw const FormatException('Nama grup wajib diisi.');
    }
    return db.transaction((txn) async {
      final grupId = await txn.insert('grup', {
        'nama': namaBersih,
        'dibuat': tanggalHariIni(),
      });
      final awal = anggotaAwal?.trim();
      if (awal != null && awal.isNotEmpty) {
        await txn.insert('anggota', {
          'grup_id': grupId,
          'nama': awal,
        });
      }
      return grupId;
    });
  }

  Future<void> hapusGrup(int grupId) async {
    await db.delete('grup', where: 'id = ?', whereArgs: [grupId]);
  }

  Future<List<Anggota>> daftarAnggota(int grupId) async {
    final rows = await db.query(
      'anggota',
      where: 'grup_id = ?',
      whereArgs: [grupId],
      orderBy: 'id ASC',
    );
    return rows.map(Anggota.fromMap).toList();
  }

  Future<int> tambahAnggota(int grupId, String nama) async {
    final namaBersih = nama.trim();
    if (namaBersih.isEmpty) {
      throw const FormatException('Nama anggota wajib diisi.');
    }
    final existing = await db.query(
      'anggota',
      columns: ['id'],
      where: 'grup_id = ? AND nama = ?',
      whereArgs: [grupId, namaBersih],
      limit: 1,
    );
    if (existing.isNotEmpty) {
      throw const FormatException('Nama anggota sudah ada di grup ini.');
    }
    return db.insert('anggota', {
      'grup_id': grupId,
      'nama': namaBersih,
    });
  }

  Future<List<Pengeluaran>> daftarPengeluaran(int grupId) async {
    final rows = await db.query(
      'pengeluaran',
      where: 'grup_id = ?',
      whereArgs: [grupId],
      orderBy: 'tanggal DESC, id DESC',
    );
    final hasil = <Pengeluaran>[];
    for (final r in rows) {
      final pId = r['id'] as int;
      final pesertaRows = await db.query(
        'peserta',
        columns: ['anggota_id'],
        where: 'pengeluaran_id = ?',
        whereArgs: [pId],
        orderBy: 'anggota_id ASC',
      );
      hasil.add(
        Pengeluaran(
          id: pId,
          grupId: r['grup_id'] as int,
          judul: r['judul'] as String,
          nominal: r['nominal'] as int,
          kategori: r['kategori'] as String,
          pembayar: r['pembayar'] as String,
          pembayarId: r['pembayar_id'] as int?,
          jumlahPeserta: r['jumlah_peserta'] as int,
          tanggal: r['tanggal'] as String,
          pesertaIds: [for (final pr in pesertaRows) pr['anggota_id'] as int],
        ),
      );
    }
    return hasil;
  }

  Future<int> tambahPengeluaran({
    required int grupId,
    required String judul,
    required int nominal,
    required String kategori,
    required int pembayarId,
    required List<int> pesertaIds,
    required String tanggal,
  }) async {
    final judulBersih = judul.trim();
    if (judulBersih.isEmpty) {
      throw const FormatException('Judul pengeluaran wajib diisi.');
    }
    if (nominal <= 0) {
      throw const FormatException('Nominal harus lebih dari 0.');
    }
    if (pesertaIds.isEmpty) {
      throw const FormatException('Pilih minimal 1 peserta.');
    }
    final pesertaTerurut = List<int>.of(pesertaIds.toSet())..sort();
    final pembagian = bagiRata(nominal, pesertaTerurut);

    return db.transaction((txn) async {
      final pembayarRows = await txn.query(
        'anggota',
        columns: ['nama'],
        where: 'id = ? AND grup_id = ?',
        whereArgs: [pembayarId, grupId],
        limit: 1,
      );
      if (pembayarRows.isEmpty) {
        throw const FormatException('Pembayar tidak ditemukan di grup.');
      }
      final namaPembayar = pembayarRows.first['nama'] as String;
      final pengeluaranId = await txn.insert('pengeluaran', {
        'grup_id': grupId,
        'judul': judulBersih,
        'nominal': nominal,
        'kategori': kategori,
        'pembayar': namaPembayar,
        'pembayar_id': pembayarId,
        'jumlah_peserta': pesertaTerurut.length,
        'tanggal': tanggal,
      });
      for (final e in pembagian.entries) {
        await txn.insert('peserta', {
          'pengeluaran_id': pengeluaranId,
          'anggota_id': e.key,
          'bagian': e.value,
        });
      }
      return pengeluaranId;
    });
  }

  Future<void> ubahPengeluaran({
    required int pengeluaranId,
    required int grupId,
    required String judul,
    required int nominal,
    required String kategori,
    required int pembayarId,
    required List<int> pesertaIds,
    required String tanggal,
  }) async {
    final judulBersih = judul.trim();
    if (judulBersih.isEmpty) {
      throw const FormatException('Judul pengeluaran wajib diisi.');
    }
    if (nominal <= 0) {
      throw const FormatException('Nominal harus lebih dari 0.');
    }
    if (pesertaIds.isEmpty) {
      throw const FormatException('Pilih minimal 1 peserta.');
    }
    final pesertaTerurut = List<int>.of(pesertaIds.toSet())..sort();
    final pembagian = bagiRata(nominal, pesertaTerurut);

    await db.transaction((txn) async {
      final pembayarRows = await txn.query(
        'anggota',
        columns: ['nama'],
        where: 'id = ? AND grup_id = ?',
        whereArgs: [pembayarId, grupId],
        limit: 1,
      );
      if (pembayarRows.isEmpty) {
        throw const FormatException('Pembayar tidak ditemukan di grup.');
      }
      final namaPembayar = pembayarRows.first['nama'] as String;
      await txn.update(
        'pengeluaran',
        {
          'judul': judulBersih,
          'nominal': nominal,
          'kategori': kategori,
          'pembayar': namaPembayar,
          'pembayar_id': pembayarId,
          'jumlah_peserta': pesertaTerurut.length,
          'tanggal': tanggal,
        },
        where: 'id = ? AND grup_id = ?',
        whereArgs: [pengeluaranId, grupId],
      );
      await txn.delete(
        'peserta',
        where: 'pengeluaran_id = ?',
        whereArgs: [pengeluaranId],
      );
      for (final e in pembagian.entries) {
        await txn.insert('peserta', {
          'pengeluaran_id': pengeluaranId,
          'anggota_id': e.key,
          'bagian': e.value,
        });
      }
    });
  }

  Future<void> hapusPengeluaran(int pengeluaranId) async {
    await db.delete(
      'pengeluaran',
      where: 'id = ?',
      whereArgs: [pengeluaranId],
    );
  }

  Future<Map<int, int>> ambilSaldo(int grupId) {
    return DatabaseHelper.saldo(db, grupId);
  }

  Future<List<Transfer>> hitungUtang(int grupId) async {
    final s = await DatabaseHelper.saldo(db, grupId);
    return sederhanakan(s);
  }

  Future<void> tandaiLunas({
    required int grupId,
    required int dariAnggotaId,
    required int keAnggotaId,
    required int nominal,
    String? tanggal,
  }) async {
    if (nominal <= 0) {
      throw const FormatException('Nominal pelunasan harus lebih dari 0.');
    }
    await db.insert('pelunasan', {
      'grup_id': grupId,
      'dari_anggota_id': dariAnggotaId,
      'ke_anggota_id': keAnggotaId,
      'nominal': nominal,
      'tanggal': tanggal ?? tanggalHariIni(),
    });
  }

  Future<List<PelunasanItem>> daftarPelunasan(int grupId) async {
    final rows = await db.rawQuery('''
      SELECT
        p.id,
        COALESCE(a1.nama, 'Anggota') AS dari_nama,
        COALESCE(a2.nama, 'Anggota') AS ke_nama,
        p.nominal,
        p.tanggal
      FROM pelunasan p
      LEFT JOIN anggota a1 ON a1.id = p.dari_anggota_id
      LEFT JOIN anggota a2 ON a2.id = p.ke_anggota_id
      WHERE p.grup_id = ?
      ORDER BY p.id DESC
    ''', [grupId]);
    return [
      for (final r in rows)
        PelunasanItem(
          id: r['id'] as int,
          dariNama: r['dari_nama'] as String,
          keNama: r['ke_nama'] as String,
          nominal: r['nominal'] as int,
          tanggal: r['tanggal'] as String,
        ),
    ];
  }

  Future<LaporanBulanan> laporanBulanan({
    required String tahunBulan,
    int? grupId,
  }) async {
    final whereClause = grupId == null
        ? 'substr(tanggal, 1, 7) = ?'
        : 'substr(tanggal, 1, 7) = ? AND grup_id = ?';
    final args = grupId == null ? [tahunBulan] : [tahunBulan, grupId];
    final rows = await db.rawQuery('''
      SELECT
        kategori,
        SUM(nominal) AS total,
        COUNT(*) AS jumlah
      FROM pengeluaran
      WHERE $whereClause
      GROUP BY kategori
      ORDER BY total DESC, kategori ASC
    ''', args);

    var grandTotal = 0;
    final list = <KategoriTotal>[];
    for (final r in rows) {
      final t = (r['total'] as int?) ?? 0;
      grandTotal += t;
      list.add(
        KategoriTotal(
          kategori: r['kategori'] as String,
          total: t,
          jumlahTransaksi: r['jumlah'] as int,
        ),
      );
    }
    return LaporanBulanan(
      tahunBulan: tahunBulan,
      total: grandTotal,
      perKategori: list,
    );
  }
}
