import 'package:flutter/material.dart';
import 'data/patungin_repo.dart';
import 'ui/auth_screen.dart';
import 'ui/beranda_tab.dart';
import 'ui/laporan_tab.dart';
import 'ui/profil_tab.dart';
import 'ui/utang_tab.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const PatunginApp());
}

class PatunginApp extends StatelessWidget {
  const PatunginApp({super.key, this.repoFuture});

  final Future<PatunginRepo>? repoFuture;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Patungin',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0F766E),
          brightness: Brightness.light,
        ),
      ),
      home: _RootGate(
        repoFuture: repoFuture ?? PatunginRepo.bukaDefault(),
      ),
    );
  }
}

class _RootGate extends StatefulWidget {
  const _RootGate({required this.repoFuture});

  final Future<PatunginRepo> repoFuture;

  @override
  State<_RootGate> createState() => _RootGateState();
}

class _RootGateState extends State<_RootGate> {
  PatunginRepo? _repo;
  Pengguna? _pengguna;
  bool _memuat = true;
  String? _galat;

  @override
  void initState() {
    super.initState();
    _inisialisasi();
  }

  Future<void> _inisialisasi() async {
    try {
      final repo = await widget.repoFuture;
      final pengguna = await repo.penggunaAktif();
      if (!mounted) return;
      setState(() {
        _repo = repo;
        _pengguna = pengguna;
        _memuat = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _galat = 'Gagal membuka database lokal: $e';
        _memuat = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_memuat) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    if (_galat != null || _repo == null) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(_galat ?? 'Terjadi kesalahan.'),
          ),
        ),
      );
    }
    final repo = _repo!;
    final pengguna = _pengguna;
    if (pengguna == null) {
      return AuthScreen(
        repo: repo,
        onMasukBerhasil: (p) => setState(() => _pengguna = p),
      );
    }
    return _ShellUtama(
      repo: repo,
      pengguna: pengguna,
      onKeluar: () async {
        await repo.keluar();
        if (!mounted) return;
        setState(() => _pengguna = null);
      },
    );
  }
}

class _ShellUtama extends StatefulWidget {
  const _ShellUtama({
    required this.repo,
    required this.pengguna,
    required this.onKeluar,
  });

  final PatunginRepo repo;
  final Pengguna pengguna;
  final Future<void> Function() onKeluar;

  @override
  State<_ShellUtama> createState() => _ShellUtamaState();
}

class _ShellUtamaState extends State<_ShellUtama> {
  int _indeks = 0;
  int _revisiData = 0;

  void _tandaiDataBerubah() {
    setState(() => _revisiData++);
  }

  @override
  Widget build(BuildContext context) {
    final halaman = [
      BerandaTab(
        repo: widget.repo,
        pengguna: widget.pengguna,
        onDataBerubah: _tandaiDataBerubah,
      ),
      UtangTab(
        repo: widget.repo,
        revisiData: _revisiData,
      ),
      LaporanTab(
        repo: widget.repo,
        revisiData: _revisiData,
      ),
      ProfilTab(
        pengguna: widget.pengguna,
        onKeluar: widget.onKeluar,
      ),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _indeks,
        children: halaman,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _indeks,
        onDestinationSelected: (i) => setState(() => _indeks = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.swap_horiz_outlined),
            selectedIcon: Icon(Icons.swap_horiz),
            label: 'Utang',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart),
            label: 'Laporan',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}
