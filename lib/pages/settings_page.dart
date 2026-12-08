import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/gempa_provider.dart';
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

    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: ListView(
        children: [
          const ListTile(
            leading: Icon(Icons.person),
            title: Text('Akun'),
            subtitle: Text('Belum terhubung (Firebase menyusul)'),
          ),
          ListTile(
            leading: const Icon(Icons.tune),
            title: Text('Ambang magnitudo: ${ambang.toStringAsFixed(1)}'),
            subtitle: Slider(
              value: ambang,
              min: 5.0,
              max: 7.0,
              divisions: 4, // 5.0, 5.5, 6.0, 6.5, 7.0
              label: ambang.toStringAsFixed(1),
              // read: hanya memanggil aksi.
              onChanged: (nilai) =>
                  context.read<GempaProvider>().ubahAmbang(nilai),
            ),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text('Keluar', style: TextStyle(color: Colors.red)),
            onTap: () => _keluar(context),
          ),
        ],
      ),
    );
  }
}
