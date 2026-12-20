import 'package:flutter/material.dart';
import '../data/patungin_repo.dart';
import '../utils/logika.dart';

class LaporanTab extends StatefulWidget {
  const LaporanTab({
    super.key,
    required this.repo,
    required this.revisiData,
  });

  final PatunginRepo repo;
  final int revisiData;

  @override
  State<LaporanTab> createState() => _LaporanTabState();
}

class _LaporanTabState extends State<LaporanTab> {
  static const _namaBulan = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  late DateTime _bulanDipilih;
  List<GrupRingkasan> _grup = const [];
  int? _grupFilterId;
  LaporanBulanan? _laporan;
  bool _memuat = true;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _bulanDipilih = DateTime(now.year, now.month);
    _muat();
  }

  @override
  void didUpdateWidget(covariant LaporanTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.revisiData != widget.revisiData) {
      _muat();
    }
  }

  String get _tahunBulan =>
      '${_bulanDipilih.year.toString().padLeft(4, '0')}-${_bulanDipilih.month.toString().padLeft(2, '0')}';

  String get _labelBulan =>
      '${_namaBulan[_bulanDipilih.month - 1]} ${_bulanDipilih.year}';

  Future<void> _muat() async {
    setState(() => _memuat = true);
    final grup = await widget.repo.daftarGrup();
    if (_grupFilterId != null && !grup.any((g) => g.id == _grupFilterId)) {
      _grupFilterId = null;
    }
    final laporan = await widget.repo.laporanBulanan(
      tahunBulan: _tahunBulan,
      grupId: _grupFilterId,
    );
    if (!mounted) return;
    setState(() {
      _grup = grup;
      _laporan = laporan;
      _memuat = false;
    });
  }

  void _geserBulan(int delta) {
    setState(() {
      _bulanDipilih = DateTime(_bulanDipilih.year, _bulanDipilih.month + delta);
    });
    _muat();
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final laporan = _laporan;

    return Scaffold(
      appBar: AppBar(title: const Text('Laporan Bulanan')),
      body: _memuat || laporan == null
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _muat,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          IconButton(
                            tooltip: 'Bulan sebelumnya',
                            onPressed: () => _geserBulan(-1),
                            icon: const Icon(Icons.chevron_left),
                          ),
                          Text(
                            _labelBulan,
                            style: tema.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          IconButton(
                            tooltip: 'Bulan berikutnya',
                            onPressed: () => _geserBulan(1),
                            icon: const Icon(Icons.chevron_right),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<int?>(
                    initialValue: _grupFilterId,
                    decoration: const InputDecoration(
                      labelText: 'Filter Grup',
                      border: OutlineInputBorder(),
                    ),
                    items: [
                      const DropdownMenuItem<int?>(
                        value: null,
                        child: Text('Semua Grup'),
                      ),
                      for (final g in _grup)
                        DropdownMenuItem<int?>(
                          value: g.id,
                          child: Text(g.nama),
                        ),
                    ],
                    onChanged: (v) {
                      _grupFilterId = v;
                      _muat();
                    },
                  ),
                  const SizedBox(height: 16),
                  Card(
                    color: tema.colorScheme.primaryContainer,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Total Pengeluaran',
                            style: tema.textTheme.labelLarge?.copyWith(
                              color: tema.colorScheme.onPrimaryContainer,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            rupiah(laporan.total),
                            style: tema.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: tema.colorScheme.onPrimaryContainer,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Pengeluaran per Kategori',
                    style: tema.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (laporan.perKategori.isEmpty)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Center(
                          child: Text(
                            'Tidak ada pengeluaran pada bulan ini.',
                            style: tema.textTheme.bodyMedium?.copyWith(
                              color: tema.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ),
                    )
                  else
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            for (var i = 0; i < laporan.perKategori.length; i++) ...[
                              if (i > 0) const SizedBox(height: 14),
                              _BarisKategori(
                                item: laporan.perKategori[i],
                                totalBulan: laporan.total,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
    );
  }
}

class _BarisKategori extends StatelessWidget {
  const _BarisKategori({
    required this.item,
    required this.totalBulan,
  });

  final KategoriTotal item;
  final int totalBulan;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final rasio = totalBulan > 0 ? item.total / totalBulan : 0.0;
    final persen = (rasio * 100).round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                '${item.kategori} (${item.jumlahTransaksi}x)',
                style: tema.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Text(
              '${rupiah(item.total)} ($persen%)',
              style: tema.textTheme.bodyMedium?.copyWith(
                color: tema.colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: rasio.clamp(0.0, 1.0),
            minHeight: 8,
          ),
        ),
      ],
    );
  }
}
