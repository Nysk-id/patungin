import 'package:flutter_test/flutter_test.dart';
import 'package:patungin/data/database_helper.dart';
import 'package:patungin/data/patungin_repo.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();
  late PatunginRepo repo;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final db = await DatabaseHelper.buka(
      inMemoryDatabasePath,
      factory: databaseFactoryFfi,
    );
    repo = PatunginRepo(db, await SharedPreferences.getInstance());
  });

  tearDown(() async {
    await repo.db.close();
  });

  test('daftar, keluar, lalu masuk kembali', () async {
    final p = await repo.daftar(
      nama: 'Izzat',
      email: 'Izzat@Mail.com',
      sandi: 'rahasia1',
    );
    expect(p.email, 'izzat@mail.com');
    expect((await repo.penggunaAktif())?.id, p.id);

    await repo.keluar();
    expect(await repo.penggunaAktif(), isNull);

    final lagi = await repo.masuk(email: 'izzat@mail.com', sandi: 'rahasia1');
    expect(lagi.id, p.id);

    expect(
      () => repo.masuk(email: 'izzat@mail.com', sandi: 'salah-sandi'),
      throwsA(isA<FormatException>()),
    );
    expect(
      () => repo.daftar(
        nama: 'Lain',
        email: 'izzat@mail.com',
        sandi: 'rahasia2',
      ),
      throwsA(isA<FormatException>()),
    );
  });

  test('pengeluaran, saldo, utang, dan pelunasan', () async {
    final grupId = await repo.tambahGrup('Kos', anggotaAwal: 'A');
    final a = (await repo.daftarAnggota(grupId)).first.id;
    final b = await repo.tambahAnggota(grupId, 'B');
    final c = await repo.tambahAnggota(grupId, 'C');

    await repo.tambahPengeluaran(
      grupId: grupId,
      judul: 'Listrik',
      nominal: 100000,
      kategori: 'Kos & Tagihan',
      pembayarId: a,
      pesertaIds: [a, b, c],
      tanggal: '2026-11-10',
    );

    final saldo = await repo.ambilSaldo(grupId);
    expect(saldo[a], 66666);
    expect(saldo[b], -33333);
    expect(saldo[c], -33333);

    final transfer = await repo.hitungUtang(grupId);
    expect(transfer.length, 2);
    expect(transfer.fold<int>(0, (jumlah, t) => jumlah + t.nominal), 66666);

    await repo.tandaiLunas(
      grupId: grupId,
      dariAnggotaId: b,
      keAnggotaId: a,
      nominal: 33333,
    );
    final sesudah = await repo.ambilSaldo(grupId);
    expect(sesudah[b], 0);
    expect(sesudah[a], 33333);
  });

  test('laporan bulanan dan hapus pengeluaran', () async {
    final grupId = await repo.tambahGrup('Kos', anggotaAwal: 'A');
    final a = (await repo.daftarAnggota(grupId)).first.id;

    final id = await repo.tambahPengeluaran(
      grupId: grupId,
      judul: 'Makan',
      nominal: 50000,
      kategori: 'Makanan',
      pembayarId: a,
      pesertaIds: [a],
      tanggal: '2026-11-12',
    );

    final laporan =
        await repo.laporanBulanan(tahunBulan: '2026-11', grupId: grupId);
    expect(laporan.total, 50000);
    expect(laporan.perKategori.single.kategori, 'Makanan');

    await repo.hapusPengeluaran(id);
    expect(await repo.daftarPengeluaran(grupId), isEmpty);
  });

  test('validasi menolak input tidak sah', () async {
    final grupId = await repo.tambahGrup('Kos', anggotaAwal: 'A');
    final a = (await repo.daftarAnggota(grupId)).first.id;

    expect(
      () => repo.tambahPengeluaran(
        grupId: grupId,
        judul: 'Salah',
        nominal: 0,
        kategori: 'Lainnya',
        pembayarId: a,
        pesertaIds: [a],
        tanggal: '2026-11-12',
      ),
      throwsA(isA<FormatException>()),
    );
    expect(
      () => repo.tambahAnggota(grupId, 'A'),
      throwsA(isA<FormatException>()),
    );
  });
}
