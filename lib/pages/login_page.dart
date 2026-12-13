import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/auth_services.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _konfirmasiController = TextEditingController();

  bool _modeDaftar = false; // false = Masuk, true = Daftar
  bool _sedangProses = false; // true saat menunggu jawaban Firebase
  String? _pesanError;

  @override
  void dispose() {
    // dibuang agar tidak memory leak.
    _emailController.dispose();
    _passwordController.dispose();
    _konfirmasiController.dispose();
    super.dispose();
  }

  void _gantiMode() {
    setState(() {
      _modeDaftar = !_modeDaftar;
      _pesanError = null;
    });
  }

  Future<void> _kirim() async {
    // Jalankan semua validator. Kalau ada yang gagal, berhenti.
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _sedangProses = true;
      _pesanError = null;
    });

    final auth = context.read<AuthService>();
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    try {
      if (_modeDaftar) {
        await auth.daftar(email, password);
      } else {
        await auth.masuk(email, password);
      }
      // Berhasil: tidak perlu Navigator. GerbangLogin mendengar
      // authStateChanges dan otomatis mengganti halaman ke HomePage.
    } on AuthGagal catch (e) {
      // mounted: pastikan halaman ini masih tampil sebelum setState.
      if (!mounted) return;
      setState(() => _pesanError = e.pesan);
    } finally {
      if (mounted) setState(() => _sedangProses = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final warna = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Logo dari aset lokal (didaftarkan di pubspec.yaml).
                  Image.asset(
                    'assets/images/logo.png',
                    height: 96,
                    semanticLabel: 'Logo Getar',
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Getar',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineLarge,
                  ),
                  Text(
                    _modeDaftar
                        ? 'Buat akun baru'
                        : 'Info gempa terkini Indonesia',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 32),
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      prefixIcon: Icon(Icons.email_outlined),
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Email wajib diisi';
                      }
                      if (!value.contains('@')) {
                        return 'Format email kamu ga valid';
                      }
                      return null; // null = valid
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _passwordController,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Password',
                      prefixIcon: Icon(Icons.lock_outline),
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.length < 6) {
                        return 'Password minimal 6 karakter ya';
                      }
                      return null;
                    },
                  ),
                  // Kolom konfirmasi hanya muncul saat mode Daftar.
                  if (_modeDaftar) ...[
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _konfirmasiController,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'Ulangi password',
                        prefixIcon: Icon(Icons.lock_reset),
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value != _passwordController.text) {
                          return 'Passwordnya ga sama';
                        }
                        return null;
                      },
                    ),
                  ],
                  // Pesan error dari Firebase (sudah bahasa Indonesia).
                  if (_pesanError != null) ...[
                    const SizedBox(height: 16),
                    Text(
                      _pesanError!,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: warna.error),
                    ),
                  ],
                  const SizedBox(height: 24),
                  FilledButton(
                    // null = tombol mati, supaya tidak ditekan dua kali.
                    onPressed: _sedangProses ? null : _kirim,
                    child: _sedangProses
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(_modeDaftar ? 'Daftar' : 'Masuk'),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: _sedangProses ? null : _gantiMode,
                    child: Text(
                      _modeDaftar
                          ? 'Sudah punya akun? Masuk'
                          : 'Belum punya akun? Daftar',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
