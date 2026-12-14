import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/gempa_provider.dart';
import '../widgets/info_sumber.dart';
import '../services/auth_services.dart';

import 'package:flutter/foundation.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  Future<void> _keluar(BuildContext context) async {
    // Ambil service dulu, karena setelah pop halaman ini sudah ditutup.
    final auth = context.read<AuthService>();
    // Tutup semua halaman di atas halaman pertama (gerbang login).
    Navigator.popUntil(context, (route) => route.isFirst);
    // Gerbang mendengar authStateChanges, lalu otomatis menampilkan LoginPage.
    await auth.keluar();
  }

  @override
  Widget build(BuildContext context) {
    // watch: slider ikut berubah saat nilai ambang berubah.
    final ambang = context.watch<GempaProvider>().ambang;
    // Email akun yang sedang login (di dalam build pakai watch, bukan read).
    final email = context.watch<AuthService>().penggunaSekarang?.email;
    final warnaKeluar = Theme.of(context).colorScheme.error;
    // Posisi paling kiri slider artinya "tanpa filter".
    const posisiSemua = 2.0;
    final teksAmbang = ambang == null
        ? 'Semua'
        : 'M ≥ ${ambang.toStringAsFixed(1)}';

    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      // Column: daftar pengaturan mengisi layar (Expanded),
      // info sumber menempel di paling bawah.
      body: Column(
        children: [
          Expanded(
            child: ListView(
              children: [
                ListTile(
                  leading: const Icon(Icons.person),
                  title: const Text('Akun'),
                  subtitle: Text(email ?? '-'),
                ),
                ListTile(
                  leading: const Icon(Icons.tune),
                  title: Text('Filter magnitudo: $teksAmbang'),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Slider(
                        value: ambang ?? posisiSemua,
                        min: posisiSemua,
                        max: 7.0,
                        divisions: 5, // Semua, 3, 4, 5, 6, 7
                        label: teksAmbang,
                        // read: hanya memanggil aksi.
                        // Geser ke paling kiri = filter dimatikan (null).
                        onChanged: (nilai) => context
                            .read<GempaProvider>()
                            .ubahAmbang(nilai <= posisiSemua ? null : nilai),
                      ),
                      const Text(
                        'Geser ke paling kiri untuk menampilkan semua gempa.',
                      ),
                    ],
                  ),
                ),
                // Hanya ada di mode debug (flutter run), tidak ikut ke APK release.
                if (kDebugMode)
                  ListTile(
                    leading: const Icon(Icons.bug_report),
                    title: const Text('Simulasikan gempa baru'),
                    subtitle: const Text('Khusus debug: memunculkan banner'),
                    onTap: () {
                      context.read<GempaProvider>().simulasiGempaBaru();
                      Navigator.pop(context); // kembali ke beranda
                    },
                  ),
                const Divider(),
                ListTile(
                  // Warna error dari tema: tetap merah, tapi lebih gelap
                  // sehingga kontrasnya cukup (Colors.red terlalu terang).
                  leading: Icon(Icons.logout, color: warnaKeluar),
                  title: Text('Keluar', style: TextStyle(color: warnaKeluar)),
                  onTap: () => _keluar(context),
                ),
              ],
            ),
          ),
          // SafeArea: jangan tertutup garis navigasi HP di bawah.
          const SafeArea(top: false, child: InfoSumber()),
        ],
      ),
    );
  }
}
