import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/patungin_repo.dart';
import '../utils/logika.dart';

class GrupDetailScreen extends StatefulWidget {
  const GrupDetailScreen({
    super.key,
    required this.repo,
    required this.grupId,
    required this.namaGrup,
  });

  final PatunginRepo repo;
  final int grupId;
  final String namaGrup;

  @override
  State<GrupDetailScreen> createState() => _GrupDetailScreenState();
}

class _GrupDetailScreenState extends State<GrupDetailScreen> {
  List<Anggota> _anggota = const [];
  List<Pengeluaran> _pengeluaran = const [];
  bool _memuat = true;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    setState(() => _memuat = true);
    final anggota = await widget.repo.daftarAnggota(widget.grupId);
    final pengeluaran = await widget.repo.daftarPengeluaran(widget.grupId);
    if (!mounted) return;
    setState(() {
      _anggota = anggota;
      _pengeluaran = pengeluaran;
      _memuat = false;
    });
  }

  Future<void> _tambahAnggota() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => _DialogTambahAnggota(
        repo: widget.repo,
        grupId: widget.grupId,
      ),
    );
    if (ok == true) await _muat();
  }

  Future<void> _bukaFormPengeluaran([Pengeluaran? lama]) async {
    if (_anggota.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tambahkan minimal 1 anggota terlebih dahulu.'),
        ),
      );
      return;
    }
    final hasil = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => _FormPengeluaranSheet(
        repo: widget.repo,
        grupId: widget.grupId,
        anggota: _anggota,
        pengeluaranLama: lama,
      ),
    );
    if (hasil == true) await _muat();
  }

  Future<void> _hapusPengeluaran(Pengeluaran p) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Pengeluaran'),
        content: Text('Hapus pengeluaran "${p.judul}" (${rupiah(p.nominal)})?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (yakin == true) {
      await widget.repo.hapusPengeluaran(p.id);
      await _muat();
    }
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final total = _pengeluaran.fold<int>(0, (s, p) => s + p.nominal);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.namaGrup),
        actions: [
          IconButton(
            tooltip: 'Tambah anggota',
            onPressed: _tambahAnggota,
            icon: const Icon(Icons.person_add_outlined),
          ),
        ],
      ),
      body: _memuat
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
              children: [
                Card(
                  color: tema.colorScheme.primaryContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Total Pengeluaran Grup',
                          style: tema.textTheme.labelLarge?.copyWith(
                            color: tema.colorScheme.onPrimaryContainer,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          rupiah(total),
                          style: tema.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: tema.colorScheme.onPrimaryContainer,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Anggota (${_anggota.length})',
                          style: tema.textTheme.labelMedium?.copyWith(
                            color: tema.colorScheme.onPrimaryContainer,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            for (final a in _anggota)
                              Chip(
                                label: Text(a.nama),
                                visualDensity: VisualDensity.compact,
                              ),
                            ActionChip(
                              avatar: const Icon(Icons.add, size: 16),
                              label: const Text('Tambah'),
                              visualDensity: VisualDensity.compact,
                              onPressed: _tambahAnggota,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Daftar Pengeluaran',
                  style: tema.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                if (_pengeluaran.isEmpty)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Center(
                        child: Text(
                          'Belum ada pengeluaran. Tekan tombol Tambah untuk mencatat.',
                          textAlign: TextAlign.center,
                          style: tema.textTheme.bodyMedium?.copyWith(
                            color: tema.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                  )
                else
                  for (final p in _pengeluaran)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Card(
                        child: ListTile(
                          onTap: () => _bukaFormPengeluaran(p),
                          title: Text(
                            p.judul,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text(
                            '${p.kategori} · ${p.tanggal}\nDibayar ${p.pembayar} · ${p.jumlahPeserta} peserta',
                          ),
                          isThreeLine: true,
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                rupiah(p.nominal),
                                style: tema.textTheme.titleSmall?.copyWith(
                                  color: tema.colorScheme.primary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              IconButton(
                                tooltip: 'Hapus pengeluaran',
                                onPressed: () => _hapusPengeluaran(p),
                                icon: const Icon(Icons.delete_outline),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _bukaFormPengeluaran(),
        icon: const Icon(Icons.add),
        label: const Text('Tambah Pengeluaran'),
      ),
    );
  }
}

class _FormPengeluaranSheet extends StatefulWidget {
  const _FormPengeluaranSheet({
    required this.repo,
    required this.grupId,
    required this.anggota,
    this.pengeluaranLama,
  });

  final PatunginRepo repo;
  final int grupId;
  final List<Anggota> anggota;
  final Pengeluaran? pengeluaranLama;

  @override
  State<_FormPengeluaranSheet> createState() => _FormPengeluaranSheetState();
}

class _FormPengeluaranSheetState extends State<_FormPengeluaranSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _judulCtrl;
  late final TextEditingController _nominalCtrl;
  late String _kategori;
  late String _tanggal;
  late int _pembayarId;
  late Set<int> _pesertaIds;
  String? _galat;
  bool _menyimpan = false;

  @override
  void initState() {
    super.initState();
    final lama = widget.pengeluaranLama;
    _judulCtrl = TextEditingController(text: lama?.judul ?? '');
    _nominalCtrl = TextEditingController(
      text: lama != null ? lama.nominal.toString() : '',
    );
    _kategori = lama != null &&
            PatunginRepo.daftarKategori.contains(lama.kategori)
        ? lama.kategori
        : PatunginRepo.daftarKategori.first;
    _tanggal = lama?.tanggal ?? PatunginRepo.tanggalHariIni();
    final anggotaIds = {for (final a in widget.anggota) a.id};
    _pembayarId = (lama?.pembayarId != null && anggotaIds.contains(lama!.pembayarId))
        ? lama.pembayarId!
        : widget.anggota.first.id;
    _pesertaIds = lama != null && lama.pesertaIds.isNotEmpty
        ? lama.pesertaIds.where(anggotaIds.contains).toSet()
        : Set<int>.of(anggotaIds);
    if (_pesertaIds.isEmpty) {
      _pesertaIds = Set<int>.of(anggotaIds);
    }
  }

  @override
  void dispose() {
    _judulCtrl.dispose();
    _nominalCtrl.dispose();
    super.dispose();
  }

  Future<void> _pilihTanggal() async {
    final awal = DateTime.tryParse(_tanggal) ?? DateTime.now();
    final hasil = await showDatePicker(
      context: context,
      initialDate: awal,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (hasil != null) {
      setState(() {
        _tanggal =
            '${hasil.year.toString().padLeft(4, '0')}-${hasil.month.toString().padLeft(2, '0')}-${hasil.day.toString().padLeft(2, '0')}';
      });
    }
  }

  Future<void> _simpan() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_pesertaIds.isEmpty) {
      setState(() => _galat = 'Pilih minimal 1 peserta.');
      return;
    }
    final nominal = int.tryParse(_nominalCtrl.text.trim()) ?? 0;
    setState(() {
      _menyimpan = true;
      _galat = null;
    });
    try {
      final lama = widget.pengeluaranLama;
      if (lama == null) {
        await widget.repo.tambahPengeluaran(
          grupId: widget.grupId,
          judul: _judulCtrl.text,
          nominal: nominal,
          kategori: _kategori,
          pembayarId: _pembayarId,
          pesertaIds: _pesertaIds.toList(),
          tanggal: _tanggal,
        );
      } else {
        await widget.repo.ubahPengeluaran(
          pengeluaranId: lama.id,
          grupId: widget.grupId,
          judul: _judulCtrl.text,
          nominal: nominal,
          kategori: _kategori,
          pembayarId: _pembayarId,
          pesertaIds: _pesertaIds.toList(),
          tanggal: _tanggal,
        );
      }
      if (mounted) Navigator.pop(context, true);
    } on FormatException catch (e) {
      if (mounted) setState(() => _galat = e.message);
    } finally {
      if (mounted) setState(() => _menyimpan = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final nominalPreview = int.tryParse(_nominalCtrl.text.trim()) ?? 0;
    final perOrang = (nominalPreview > 0 && _pesertaIds.isNotEmpty)
        ? nominalPreview ~/ _pesertaIds.length
        : 0;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        16 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.pengeluaranLama == null
                    ? 'Tambah Pengeluaran'
                    : 'Ubah Pengeluaran',
                style: tema.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _judulCtrl,
                decoration: const InputDecoration(
                  labelText: 'Judul Pengeluaran',
                  hintText: 'Misal: Makan siang, Token listrik',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Judul wajib diisi'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _nominalCtrl,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  labelText: 'Nominal (Rp)',
                  border: OutlineInputBorder(),
                  prefixText: 'Rp ',
                ),
                validator: (v) {
                  final n = int.tryParse(v?.trim() ?? '') ?? 0;
                  if (n <= 0) return 'Masukkan nominal lebih dari 0';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: _kategori,
                      decoration: const InputDecoration(
                        labelText: 'Kategori',
                        border: OutlineInputBorder(),
                      ),
                      items: [
                        for (final k in PatunginRepo.daftarKategori)
                          DropdownMenuItem(value: k, child: Text(k)),
                      ],
                      onChanged: (v) {
                        if (v != null) setState(() => _kategori = v);
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: InkWell(
                      onTap: _pilihTanggal,
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Tanggal',
                          border: OutlineInputBorder(),
                          suffixIcon: Icon(Icons.calendar_today_outlined),
                        ),
                        child: Text(_tanggal),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<int>(
                initialValue: _pembayarId,
                decoration: const InputDecoration(
                  labelText: 'Dibayar oleh',
                  border: OutlineInputBorder(),
                ),
                items: [
                  for (final a in widget.anggota)
                    DropdownMenuItem(value: a.id, child: Text(a.nama)),
                ],
                onChanged: (v) {
                  if (v != null) setState(() => _pembayarId = v);
                },
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Peserta Patungan (${_pesertaIds.length}/${widget.anggota.length})',
                    style: tema.textTheme.titleSmall,
                  ),
                  if (perOrang > 0)
                    Text(
                      'Sekitar ${rupiah(perOrang)}/orang',
                      style: tema.textTheme.bodySmall?.copyWith(
                        color: tema.colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              for (final a in widget.anggota)
                CheckboxListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  value: _pesertaIds.contains(a.id),
                  title: Text(a.nama),
                  onChanged: (dipilih) {
                    setState(() {
                      if (dipilih == true) {
                        _pesertaIds.add(a.id);
                      } else {
                        _pesertaIds.remove(a.id);
                      }
                      _galat = null;
                    });
                  },
                ),
              if (_galat != null) ...[
                const SizedBox(height: 8),
                Text(
                  _galat!,
                  style: TextStyle(color: tema.colorScheme.error),
                ),
              ],
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed:
                          _menyimpan ? null : () => Navigator.pop(context, false),
                      child: const Text('Batal'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: _menyimpan ? null : _simpan,
                      child: Text(_menyimpan ? 'Menyimpan...' : 'Simpan'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DialogTambahAnggota extends StatefulWidget {
  const _DialogTambahAnggota({required this.repo, required this.grupId});

  final PatunginRepo repo;
  final int grupId;

  @override
  State<_DialogTambahAnggota> createState() => _DialogTambahAnggotaState();
}

class _DialogTambahAnggotaState extends State<_DialogTambahAnggota> {
  final _ctrl = TextEditingController();
  String? _galat;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    try {
      await widget.repo.tambahAnggota(widget.grupId, _ctrl.text);
      if (mounted) Navigator.pop(context, true);
    } on FormatException catch (e) {
      setState(() => _galat = e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Tambah Anggota'),
      content: TextField(
        controller: _ctrl,
        autofocus: true,
        decoration: InputDecoration(
          labelText: 'Nama Anggota',
          border: const OutlineInputBorder(),
          errorText: _galat,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Batal'),
        ),
        FilledButton(onPressed: _simpan, child: const Text('Tambah')),
      ],
    );
  }
}
