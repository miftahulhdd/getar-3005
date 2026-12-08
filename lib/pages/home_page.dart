import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/gempa.dart';
import '../models/sumber_gempa.dart';
import '../providers/gempa_provider.dart';
import '../widgets/gempa_tile.dart';
import '../widgets/kartu_gempa_terbaru.dart';
import 'detail_page.dart';
import 'settings_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  void _bukaDetail(BuildContext context, Gempa gempa) {
    // Kirim data lewat constructor DetailPage.
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => DetailPage(gempa: gempa)),
    );
  }

  @override
  Widget build(BuildContext context) {
    // watch = halaman ini dibangun ulang setiap provider berubah.
    final provider = context.watch<GempaProvider>();
    final terbaru = provider.gempaTerbaru;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Getar.'),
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
      body: Column(
        children: [
          // Banner muncul kalau timer menemukan gempa baru.
          if (provider.adaGempaBaru && terbaru != null)
            MaterialBanner(
              leading: const Icon(Icons.notifications_active),
              content: Text(
                'Gempa baru! M ${terbaru.magnitudo.toStringAsFixed(1)} - '
                '${terbaru.wilayah}',
              ),
              actions: [
                TextButton(
                  onPressed: () =>
                      context.read<GempaProvider>().tutupInfoGempaBaru(),
                  child: const Text('Tutup'),
                ),
              ],
            ),

          // Kartu gempa paling baru dari autogempa.json
          if (terbaru != null)
            KartuGempaTerbaru(
              gempa: terbaru,
              onTap: () => _bukaDetail(context, terbaru),
            ),

          // Pilihan sumber daftar: Dirasakan / M5+
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: SizedBox(
              width: double.infinity,
              child: SegmentedButton<SumberGempa>(
                segments: [
                  for (final s in SumberGempa.values)
                    ButtonSegment(value: s, label: Text(s.label)),
                ],
                selected: {provider.sumber},
                onSelectionChanged: (pilihan) =>
                    context.read<GempaProvider>().ubahSumber(pilihan.first),
              ),
            ),
          ),

          // Expanded = daftar mengisi sisa tinggi layar.
          Expanded(
            // Tarik layar ke bawah untuk refresh (pull-to-refresh).
            child: RefreshIndicator(
              onRefresh: () => context.read<GempaProvider>().muatUlang(),
              child: _isiDaftar(context, provider),
            ),
          ),
        ],
      ),
    );
  }

  // Memilih tampilan sesuai 4 keadaan: loading, error, kosong, data.
  Widget _isiDaftar(BuildContext context, GempaProvider provider) {
    final daftar = provider.gempaTersaring;

    // 1. Loading (belum ada data sama sekali)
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
          onPressed: () => context.read<GempaProvider>().muatUlang(),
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
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
            child: Text(
              'Menampilkan ${daftar.length} dari ${provider.jumlahSemua} '
              'gempa (M ≥ ${provider.ambang.toStringAsFixed(1)})',
            ),
          );
        }
        final gempa = daftar[index - 1];
        return GempaTile(
          gempa: gempa,
          onTap: () => _bukaDetail(context, gempa),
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
        const SizedBox(height: 40),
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
