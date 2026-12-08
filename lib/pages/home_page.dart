import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/gempa_provider.dart';
import '../widgets/gempa_tile.dart';
import 'detail_page.dart';
import 'settings_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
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
      // Tarik layar ke bawah untuk refresh (pull-to-refresh).
      body: RefreshIndicator(
        onRefresh: () => context.read<GempaProvider>().muatGempa(),
        child: _isiHalaman(context),
      ),
    );
  }

  // Memilih tampilan sesuai 4 keadaan: loading, error, kosong, data.
  Widget _isiHalaman(BuildContext context) {
    // watch = halaman ini dibangun ulang setiap provider berubah.
    final provider = context.watch<GempaProvider>();
    final daftar = provider.gempaTersaring;

    // 1. Loading (pertama kali, belum ada data sama sekali)
    if (provider.isLoading && provider.jumlahSemua == 0) {
      return const Center(child: CircularProgressIndicator());
    }

    // 2. Error + tombol coba lagi
    if (provider.pesanError != null) {
      return _PesanTengah(
        ikon: Icons.wifi_off,
        pesan: provider.pesanError!,
        tombol: FilledButton.icon(
          // read = hanya memanggil aksi, tidak perlu membangun ulang.
          onPressed: () => context.read<GempaProvider>().muatGempa(),
          icon: const Icon(Icons.refresh),
          label: const Text('Coba lagi'),
        ),
      );
    }

    // 3. Kosong
    if (daftar.isEmpty) {
      return _PesanTengah(
        ikon: Icons.inbox_outlined,
        pesan:
            'Tidak ada gempa dengan magnitudo '
            '≥ ${provider.ambang.toStringAsFixed(1)}',
      );
    }

    // 4. Data
    // ListView.builder agar hanya membangun item yang terlihat di layar.
    return ListView.builder(
      itemCount: daftar.length + 1, // +1 untuk baris keterangan di atas
      itemBuilder: (context, index) {
        if (index == 0) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Text(
              'Menampilkan ${daftar.length} dari ${provider.jumlahSemua} '
              'gempa (M ≥ ${provider.ambang.toStringAsFixed(1)})',
            ),
          );
        }
        final gempa = daftar[index - 1];
        return GempaTile(
          gempa: gempa,
          onTap: () {
            // Kirim data lewat constructor DetailPage.
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => DetailPage(gempa: gempa)),
            );
          },
        );
      },
    );
  }
}

// Ikon + pesan di tengah layar, dipakai untuk keadaan error dan kosong.
class _PesanTengah extends StatelessWidget {
  final IconData ikon;
  final String pesan;
  final Widget? tombol;

  const _PesanTengah({required this.ikon, required this.pesan, this.tombol});

  @override
  Widget build(BuildContext context) {
    // Dibungkus ListView agar tetap bisa ditarik (pull-to-refresh).
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(32),
      children: [
        const SizedBox(height: 80),
        Icon(ikon, size: 64, color: Colors.grey),
        const SizedBox(height: 16),
        Text(pesan, textAlign: TextAlign.center),
        if (tombol != null) ...[
          const SizedBox(height: 16),
          Center(child: tombol),
        ],
      ],
    );
  }
}
