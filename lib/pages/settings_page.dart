import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/gempa_provider.dart';
import '../widgets/info_sumber.dart';
import 'login_page.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  void _keluar(BuildContext context) {
    // Hapus semua halaman di stack, lalu tampilkan loginpage.
    // (route) => false artinya jangan sisakan satupun halaman lama.
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LoginPage()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    // watch: slider ikut berubah saat nilai ambang berubah.
    final ambang = context.watch<GempaProvider>().ambang;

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
                const ListTile(
                  leading: Icon(Icons.person),
                  title: Text('Akun'),
                  subtitle: Text('Belum terhubung (Firebase menyusul)'),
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
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.logout, color: Colors.red),
                  title: const Text(
                    'Keluar',
                    style: TextStyle(color: Colors.red),
                  ),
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
