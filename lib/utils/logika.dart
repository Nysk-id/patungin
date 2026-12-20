import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';

/// [pesertaTerurut] harus sudah urut menurut anggota.id.
Map<int, int> bagiRata(int nominal, List<int> pesertaTerurut) {
  if (nominal <= 0) throw ArgumentError('Nominal harus lebih dari 0');
  if (pesertaTerurut.isEmpty) throw ArgumentError('Peserta kosong');
  final n = pesertaTerurut.length;
  final dasar = nominal ~/ n, sisa = nominal % n;
  return {
    for (var i = 0; i < n; i++) pesertaTerurut[i]: dasar + (i < sisa ? 1 : 0),
  };
}

class Transfer {
  const Transfer(this.dari, this.ke, this.nominal);
  final int dari, ke, nominal;
}

/// Saldo positif berarti piutang, negatif berarti utang.
/// Heuristik greedy: semua utang selesai, jumlah transfer belum tentu paling sedikit.
List<Transfer> sederhanakan(Map<int, int> saldo) {
  if (saldo.values.fold(0, (a, b) => a + b) != 0) {
    throw ArgumentError('Jumlah saldo harus nol');
  }
  final sisa = Map.of(saldo);
  final hasil = <Transfer>[];
  while (sisa.values.any((v) => v != 0)) {
    final debitur = sisa.entries.reduce((a, b) => b.value < a.value ? b : a);
    final kreditur = sisa.entries.reduce((a, b) => b.value > a.value ? b : a);
    final nilai = min(-debitur.value, kreditur.value);
    hasil.add(Transfer(debitur.key, kreditur.key, nilai));
    sisa[debitur.key] = debitur.value + nilai;
    sisa[kreditur.key] = kreditur.value - nilai;
  }
  return hasil;
}

String rupiah(int nilai) {
  final angka = nilai.abs().toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => '.');
  return '${nilai < 0 ? '-' : ''}Rp $angka';
}

String buatSalt() {
  final r = Random.secure();
  return base64Encode(List.generate(16, (_) => r.nextInt(256)));
}

/// PBKDF2-HMAC-SHA256, satu blok (32 byte).
String hashSandi(String sandi, String salt, {int iterasi = 10000}) {
  final hmac = Hmac(sha256, utf8.encode(sandi));
  var u = hmac.convert([...base64Decode(salt), 0, 0, 0, 1]).bytes;
  final t = List<int>.of(u);
  for (var i = 1; i < iterasi; i++) {
    u = hmac.convert(u).bytes;
    for (var j = 0; j < t.length; j++) {
      t[j] ^= u[j];
    }
  }
  return base64Encode(t);
}
