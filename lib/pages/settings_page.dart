import 'package:flutter/material.dart';

import 'login_page.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  void _keluar(BuildContext context) {
    // Hapus SEMUA halaman di stack, lalu tampilkan loginpage.
    // (route) => false artinya jangan sisakan satupun halaman lama.
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LoginPage()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: ListView(
        children: [
          const ListTile(
            leading: Icon(Icons.person),
            title: Text('Akun'),
            subtitle: Text('Belum terhubung (Firebase menyusul)'),
          ),
          const ListTile(
            leading: Icon(Icons.tune),
            title: Text('Ambang magnitudo'),
            subtitle: Text('Segera hadir'),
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
