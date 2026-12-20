import 'package:flutter/material.dart';
import '../data/patungin_repo.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({
    super.key,
    required this.repo,
    required this.onMasukBerhasil,
  });

  final PatunginRepo repo;
  final ValueChanged<Pengguna> onMasukBerhasil;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool _modeDaftar = false;
  bool _sembunyiSandi = true;
  bool _memuat = false;
  String? _galat;

  final _formKey = GlobalKey<FormState>();
  final _namaCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _waCtrl = TextEditingController();
  final _sandiCtrl = TextEditingController();

  @override
  void dispose() {
    _namaCtrl.dispose();
    _emailCtrl.dispose();
    _waCtrl.dispose();
    _sandiCtrl.dispose();
    super.dispose();
  }

  Future<void> _kirim() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _memuat = true;
      _galat = null;
    });
    try {
      final Pengguna pengguna;
      if (_modeDaftar) {
        pengguna = await widget.repo.daftar(
          nama: _namaCtrl.text,
          email: _emailCtrl.text,
          whatsapp: _waCtrl.text,
          sandi: _sandiCtrl.text,
        );
      } else {
        pengguna = await widget.repo.masuk(
          email: _emailCtrl.text,
          sandi: _sandiCtrl.text,
        );
      }
      if (!mounted) return;
      widget.onMasukBerhasil(pengguna);
    } on FormatException catch (e) {
      if (!mounted) return;
      setState(() => _galat = e.message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _galat = 'Terjadi kesalahan. Silakan coba lagi.');
    } finally {
      if (mounted) setState(() => _memuat = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Icon(
                      Icons.account_balance_wallet_outlined,
                      size: 52,
                      color: tema.colorScheme.primary,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Patungin',
                      textAlign: TextAlign.center,
                      style: tema.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: tema.colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Catat pengeluaran bersama mahasiswa secara lokal',
                      textAlign: TextAlign.center,
                      style: tema.textTheme.bodyMedium?.copyWith(
                        color: tema.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 24),
                    SegmentedButton<bool>(
                      segments: const [
                        ButtonSegment<bool>(
                          value: false,
                          label: Text('Masuk'),
                        ),
                        ButtonSegment<bool>(
                          value: true,
                          label: Text('Daftar'),
                        ),
                      ],
                      selected: {_modeDaftar},
                      onSelectionChanged: _memuat
                          ? null
                          : (pilihan) {
                              setState(() {
                                _modeDaftar = pilihan.first;
                                _galat = null;
                              });
                            },
                    ),
                    const SizedBox(height: 20),
                    if (_modeDaftar) ...[
                      TextFormField(
                        controller: _namaCtrl,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Nama Lengkap',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.person_outline),
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Nama wajib diisi'
                            : null,
                      ),
                      const SizedBox(height: 14),
                    ],
                    TextFormField(
                      controller: _emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Email',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.email_outlined),
                      ),
                      validator: (v) {
                        final nilai = v?.trim() ?? '';
                        if (nilai.isEmpty || !nilai.contains('@')) {
                          return 'Masukkan email yang valid';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    if (_modeDaftar) ...[
                      TextFormField(
                        controller: _waCtrl,
                        keyboardType: TextInputType.phone,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Nomor WhatsApp (opsional)',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.phone_outlined),
                        ),
                      ),
                      const SizedBox(height: 14),
                    ],
                    TextFormField(
                      controller: _sandiCtrl,
                      obscureText: _sembunyiSandi,
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => _memuat ? null : _kirim(),
                      decoration: InputDecoration(
                        labelText: 'Kata Sandi',
                        border: const OutlineInputBorder(),
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          tooltip: _sembunyiSandi
                              ? 'Tampilkan kata sandi'
                              : 'Sembunyikan kata sandi',
                          onPressed: () {
                            setState(() => _sembunyiSandi = !_sembunyiSandi);
                          },
                          icon: Icon(
                            _sembunyiSandi
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                        ),
                      ),
                      validator: (v) {
                        if (v == null || v.isEmpty) {
                          return 'Kata sandi wajib diisi';
                        }
                        if (_modeDaftar && v.length < 6) {
                          return 'Minimal 6 karakter';
                        }
                        return null;
                      },
                    ),
                    if (_galat != null) ...[
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: tema.colorScheme.errorContainer,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          _galat!,
                          style: TextStyle(
                            color: tema.colorScheme.onErrorContainer,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 20),
                    FilledButton(
                      onPressed: _memuat ? null : _kirim,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: _memuat
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : Text(_modeDaftar ? 'Buat Akun' : 'Masuk'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
