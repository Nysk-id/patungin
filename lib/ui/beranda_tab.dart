import 'package:flutter/material.dart';
import '../data/patungin_repo.dart';
import '../utils/logika.dart';
import 'grup_detail_screen.dart';

class BerandaTab extends StatefulWidget {
  const BerandaTab({
    super.key,
    required this.repo,
    required this.pengguna,
    required this.onDataBerubah,
  });

  final PatunginRepo repo;
  final Pengguna pengguna;
  final VoidCallback onDataBerubah;

  @override
  State<BerandaTab> createState() => _BerandaTabState();
}

class _BerandaTabState extends State<BerandaTab> {
  List<GrupRingkasan> _grup = const [];
  bool _memuat = true;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    setState(() => _memuat = true);
    final data = await widget.repo.daftarGrup();
    if (!mounted) return;
    setState(() {
      _grup = data;
      _memuat = false;
    });
  }

  Future<void> _tambahGrupDialog() async {
    final berhasil = await showDialog<bool>(
      context: context,
      builder: (ctx) => _DialogTambahGrup(
        repo: widget.repo,
        namaPengguna: widget.pengguna.nama,
      ),
    );
    if (berhasil == true) {
      await _muat();
      widget.onDataBerubah();
    }
  }

  Future<void> _tambahAnggotaDialog(GrupRingkasan grup) async {
    final berhasil = await showDialog<bool>(
      context: context,
      builder: (ctx) => _DialogTambahAnggotaGrup(
        repo: widget.repo,
        grup: grup,
      ),
    );
    if (berhasil == true) {
      await _muat();
      widget.onDataBerubah();
    }
  }

  Future<void> _hapusGrupDialog(GrupRingkasan grup) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Grup'),
        content: Text(
          'Hapus grup "${grup.nama}" beserta semua anggota dan pengeluarannya?',
        ),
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
      await widget.repo.hapusGrup(grup.id);
      await _muat();
      widget.onDataBerubah();
    }
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Patungin'),
      ),
      body: _memuat
          ? const Center(child: CircularProgressIndicator())
          : _grup.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.group_add_outlined,
                          size: 56,
                          color: tema.colorScheme.primary,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Belum ada grup',
                          style: tema.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Buat grup patungan untuk kos, makan bareng, atau acara kampus.',
                          textAlign: TextAlign.center,
                          style: tema.textTheme.bodyMedium?.copyWith(
                            color: tema.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _muat,
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
                    itemCount: _grup.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final g = _grup[index];
                      return Card(
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () async {
                            await Navigator.push<void>(
                              context,
                              MaterialPageRoute(
                                builder: (_) => GrupDetailScreen(
                                  repo: widget.repo,
                                  grupId: g.id,
                                  namaGrup: g.nama,
                                ),
                              ),
                            );
                            await _muat();
                            widget.onDataBerubah();
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  backgroundColor:
                                      tema.colorScheme.primaryContainer,
                                  foregroundColor:
                                      tema.colorScheme.onPrimaryContainer,
                                  child: Text(
                                    g.nama.isNotEmpty
                                        ? g.nama[0].toUpperCase()
                                        : 'G',
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        g.nama,
                                        style: tema.textTheme.titleMedium
                                            ?.copyWith(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${g.jumlahAnggota} anggota · ${g.jumlahPengeluaran} pengeluaran',
                                        style: tema.textTheme.bodySmall
                                            ?.copyWith(
                                          color: tema
                                              .colorScheme.onSurfaceVariant,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        'Total: ${rupiah(g.totalPengeluaran)}',
                                        style: tema.textTheme.bodyMedium
                                            ?.copyWith(
                                          color: tema.colorScheme.primary,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Tambah anggota',
                                  onPressed: () => _tambahAnggotaDialog(g),
                                  icon: const Icon(Icons.person_add_outlined),
                                ),
                                IconButton(
                                  tooltip: 'Hapus grup',
                                  onPressed: () => _hapusGrupDialog(g),
                                  icon: const Icon(Icons.delete_outline),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _tambahGrupDialog,
        icon: const Icon(Icons.add),
        label: const Text('Tambah Grup'),
      ),
    );
  }
}

// Dialog dibuat sebagai widget tersendiri agar TextEditingController dibuang
// setelah dialog benar-benar hilang dari layar, bukan sebelum animasi tutup selesai.
class _DialogTambahGrup extends StatefulWidget {
  const _DialogTambahGrup({required this.repo, required this.namaPengguna});

  final PatunginRepo repo;
  final String namaPengguna;

  @override
  State<_DialogTambahGrup> createState() => _DialogTambahGrupState();
}

class _DialogTambahGrupState extends State<_DialogTambahGrup> {
  final _namaCtrl = TextEditingController();
  bool _tambahSaya = true;
  String? _galat;

  @override
  void dispose() {
    _namaCtrl.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    try {
      await widget.repo.tambahGrup(
        _namaCtrl.text,
        anggotaAwal: _tambahSaya ? widget.namaPengguna : null,
      );
      if (mounted) Navigator.pop(context, true);
    } on FormatException catch (e) {
      setState(() => _galat = e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Tambah Grup'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _namaCtrl,
            autofocus: true,
            decoration: InputDecoration(
              labelText: 'Nama Grup',
              hintText: 'Misal: Kos Melati, KKN Desa',
              border: const OutlineInputBorder(),
              errorText: _galat,
            ),
          ),
          const SizedBox(height: 8),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            value: _tambahSaya,
            onChanged: (v) => setState(() => _tambahSaya = v ?? true),
            title: Text('Tambahkan ${widget.namaPengguna}'),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Batal'),
        ),
        FilledButton(onPressed: _simpan, child: const Text('Simpan')),
      ],
    );
  }
}

class _DialogTambahAnggotaGrup extends StatefulWidget {
  const _DialogTambahAnggotaGrup({required this.repo, required this.grup});

  final PatunginRepo repo;
  final GrupRingkasan grup;

  @override
  State<_DialogTambahAnggotaGrup> createState() =>
      _DialogTambahAnggotaGrupState();
}

class _DialogTambahAnggotaGrupState extends State<_DialogTambahAnggotaGrup> {
  final _namaCtrl = TextEditingController();
  String? _galat;

  @override
  void dispose() {
    _namaCtrl.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    try {
      await widget.repo.tambahAnggota(widget.grup.id, _namaCtrl.text);
      if (mounted) Navigator.pop(context, true);
    } on FormatException catch (e) {
      setState(() => _galat = e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Tambah Anggota - ${widget.grup.nama}'),
      content: TextField(
        controller: _namaCtrl,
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
