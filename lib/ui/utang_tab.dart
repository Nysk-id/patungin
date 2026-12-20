import 'package:flutter/material.dart';
import '../data/patungin_repo.dart';
import '../utils/logika.dart';

class UtangTab extends StatefulWidget {
  const UtangTab({
    super.key,
    required this.repo,
    required this.revisiData,
  });

  final PatunginRepo repo;
  final int revisiData;

  @override
  State<UtangTab> createState() => _UtangTabState();
}

class _UtangTabState extends State<UtangTab> {
  List<GrupRingkasan> _grup = const [];
  int? _grupDipilihId;
  Map<int, String> _namaAnggota = const {};
  Map<int, int> _saldo = const {};
  List<Transfer> _transfers = const [];
  List<PelunasanItem> _riwayat = const [];
  bool _memuat = true;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  @override
  void didUpdateWidget(covariant UtangTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.revisiData != widget.revisiData) {
      _muat();
    }
  }

  Future<void> _muat() async {
    setState(() => _memuat = true);
    final grup = await widget.repo.daftarGrup();
    int? targetId = _grupDipilihId;
    if (grup.isEmpty) {
      targetId = null;
    } else if (targetId == null || !grup.any((g) => g.id == targetId)) {
      targetId = grup.first.id;
    }

    if (targetId == null) {
      if (!mounted) return;
      setState(() {
        _grup = grup;
        _grupDipilihId = null;
        _namaAnggota = const {};
        _saldo = const {};
        _transfers = const [];
        _riwayat = const [];
        _memuat = false;
      });
      return;
    }

    final anggota = await widget.repo.daftarAnggota(targetId);
    final saldo = await widget.repo.ambilSaldo(targetId);
    final transfers = sederhanakan(saldo);
    final riwayat = await widget.repo.daftarPelunasan(targetId);

    if (!mounted) return;
    setState(() {
      _grup = grup;
      _grupDipilihId = targetId;
      _namaAnggota = {for (final a in anggota) a.id: a.nama};
      _saldo = saldo;
      _transfers = transfers;
      _riwayat = riwayat;
      _memuat = false;
    });
  }

  Future<void> _tandaiLunas(Transfer t) async {
    final grupId = _grupDipilihId;
    if (grupId == null) return;
    final dari = _namaAnggota[t.dari] ?? 'Anggota ${t.dari}';
    final ke = _namaAnggota[t.ke] ?? 'Anggota ${t.ke}';

    final yakin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Tandai Lunas'),
        content: Text(
          'Tandai pembayaran dari $dari ke $ke sebesar ${rupiah(t.nominal)} sebagai lunas?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Tandai Lunas'),
          ),
        ],
      ),
    );
    if (yakin == true) {
      await widget.repo.tandaiLunas(
        grupId: grupId,
        dariAnggotaId: t.dari,
        keAnggotaId: t.ke,
        nominal: t.nominal,
      );
      await _muat();
    }
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Papan Utang')),
      body: _memuat
          ? const Center(child: CircularProgressIndicator())
          : _grup.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      'Belum ada grup. Buat grup di tab Beranda untuk melihat ringkasan utang.',
                      textAlign: TextAlign.center,
                      style: tema.textTheme.bodyMedium?.copyWith(
                        color: tema.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _muat,
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      DropdownButtonFormField<int>(
                        initialValue: _grupDipilihId,
                        decoration: const InputDecoration(
                          labelText: 'Pilih Grup',
                          border: OutlineInputBorder(),
                        ),
                        items: [
                          for (final g in _grup)
                            DropdownMenuItem(value: g.id, child: Text(g.nama)),
                        ],
                        onChanged: (v) {
                          if (v != null) {
                            _grupDipilihId = v;
                            _muat();
                          }
                        },
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Daftar Utang Disarankan',
                        style: tema.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (_transfers.isEmpty)
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.check_circle_outline,
                                  color: tema.colorScheme.primary,
                                ),
                                const SizedBox(width: 12),
                                const Expanded(
                                  child: Text(
                                    'Semua utang di grup ini sudah lunas.',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      else
                        for (final t in _transfers)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Card(
                              child: Padding(
                                padding: const EdgeInsets.all(14),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            '${_namaAnggota[t.dari] ?? 'Anggota'} -> ${_namaAnggota[t.ke] ?? 'Anggota'}',
                                            style: tema.textTheme.titleSmall
                                                ?.copyWith(
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            rupiah(t.nominal),
                                            style: tema.textTheme.titleMedium
                                                ?.copyWith(
                                              color: tema.colorScheme.primary,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    FilledButton.tonal(
                                      onPressed: () => _tandaiLunas(t),
                                      child: const Text('Tandai lunas'),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                      if (_saldo.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        Text(
                          'Saldo Bersih Anggota',
                          style: tema.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Card(
                          child: Column(
                            children: [
                              for (final e in _saldo.entries)
                                ListTile(
                                  dense: true,
                                  title: Text(
                                    _namaAnggota[e.key] ?? 'Anggota ${e.key}',
                                  ),
                                  trailing: Text(
                                    rupiah(e.value),
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      color: e.value > 0
                                          ? tema.colorScheme.primary
                                          : (e.value < 0
                                              ? tema.colorScheme.error
                                              : tema.colorScheme
                                                  .onSurfaceVariant),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                      if (_riwayat.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        Text(
                          'Riwayat Pelunasan',
                          style: tema.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Card(
                          child: Column(
                            children: [
                              for (final r in _riwayat)
                                ListTile(
                                  dense: true,
                                  title: Text('${r.dariNama} -> ${r.keNama}'),
                                  subtitle: Text(r.tanggal),
                                  trailing: Text(rupiah(r.nominal)),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
    );
  }
}
