import 'package:flutter/material.dart';

import '../models/dummy_gempa.dart';
import '../widgets/gempa_tile.dart';
import 'detail_page.dart';
import 'settings_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final daftar = dummyGempa;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gempa Terkini'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: 'Pengaturan',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SettingsPage()),
              );
            },
          ),
        ],
      ),
      // ListView.builder agar hanya membangun item yang terlihat di layar.
      body: ListView.builder(
        itemCount: daftar.length,
        itemBuilder: (context, index) {
          final gempa = daftar[index];
          return GempaTile(
            gempa: gempa,
            onTap: () {
              // Kirim data lewat constructor DetailPage.
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => DetailPage(gempa: gempa),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
