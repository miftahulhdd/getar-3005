import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/gempa.dart';
import '../models/sumber_gempa.dart';
import '../providers/gempa_provider.dart';
import '../widgets/gempa_tile.dart';
import '../widgets/kartu_gempa_terbaru.dart';
import 'detail_page.dart';
import 'settings_page.dart';
import 'tersimpan_page.dart';
import '../widgets/info_sumber.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  void _bukaDetail(BuildContext context, Gempa gempa) {
    // Kalau gempa ini sama dengan gempa terbaru, pakai data gempa terbaru
    // karena hanya data itu yang punya nama file Shakemap yang pasti benar.
    final terbaru = context.read<GempaProvider>().gempaTerbaru;
    final data = (terbaru != null && terbaru.waktu == gempa.waktu)
        ? terbaru
        : gempa;

    // Kirim data lewat constructor DetailPage.
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => DetailPage(gempa: data)),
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
            icon: const Icon(Icons.bookmarks_outlined),
            tooltip: 'Gempa tersimpan',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const TersimpanPage()),
              );
            },
          ),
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
          // Banner tetap di atas (tidak ikut di-scroll) agar tidak terlewat.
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

          Expanded(
            // NestedScrollView = bagian "header" di atas + daftar di bawah,
            // di-scroll bersama seperti satu halaman.
            child: NestedScrollView(
              headerSliverBuilder: (context, innerBoxIsScrolled) => [
                // 1. Kartu gempa terbaru: ikut ter-scroll lalu hilang ke atas.
                if (terbaru != null)
                  SliverToBoxAdapter(
                    child: KartuGempaTerbaru(
                      gempa: terbaru,
                      onTap: () => _bukaDetail(context, terbaru),
                    ),
                  ),

                // 2. Tombol Dirasakan / M5+: menempel (sticky) di atas.
                PinnedHeaderSliver(child: _PilihanSumber(provider: provider)),
              ],
              // 3. Daftar gempa di bawah header.
              body: RefreshIndicator(
                // Tarik layar ke bawah untuk refresh (pull-to-refresh).
                onRefresh: () => context.read<GempaProvider>().muatUlang(),
                child: _isiDaftar(context, provider),
              ),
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
      final ambang = provider.ambang;
      return _PesanTengah(
        ikon: Icons.inbox_outlined,
        pesan: ambang == null
            ? 'Belum ada data gempa.'
            : 'Tidak ada gempa dengan magnitudo ≥ ${ambang.toStringAsFixed(1)}',
      );
    }

    // 4. Data
    // ListView.builder agar hanya membangun item yang terlihat di layar.
    return ListView.builder(
      // +2: baris keterangan di atas dan info sumber di paling bawah
      itemCount: daftar.length + 2,
      itemBuilder: (context, index) {
        if (index == 0) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
            child: Text(_keterangan(provider, daftar.length)),
          );
        }
        if (index == daftar.length + 1) return const InfoSumber();
        final gempa = daftar[index - 1];
        return GempaTile(
          gempa: gempa,
          onTap: () => _bukaDetail(context, gempa),
        );
      },
    );
  }
}

// Teks di atas daftar, berbeda kalau filter aktif atau tidak.
String _keterangan(GempaProvider provider, int jumlahTampil) {
  final ambang = provider.ambang;
  if (ambang == null) return 'Menampilkan semua $jumlahTampil gempa';
  return 'Menampilkan $jumlahTampil dari ${provider.jumlahSemua} gempa '
      '(M ≥ ${ambang.toStringAsFixed(1)})';
}

// Tombol pilihan sumber daftar: Dirasakan / M5+.
class _PilihanSumber extends StatelessWidget {
  final GempaProvider provider;

  const _PilihanSumber({required this.provider});

  @override
  Widget build(BuildContext context) {
    return Container(
      // Diberi warna latar agar daftar yang lewat di belakangnya tertutup.
      color: Theme.of(context).colorScheme.surface,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: SegmentedButton<SumberGempa>(
        segments: [
          for (final s in SumberGempa.values)
            ButtonSegment(value: s, label: Text(s.label)),
        ],
        selected: {provider.sumber},
        onSelectionChanged: (pilihan) =>
            context.read<GempaProvider>().ubahSumber(pilihan.first),
      ),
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
        if (tombol != null) ...[
          const SizedBox(height: 16),
          Center(child: tombol),
        ],
        const SizedBox(height: 40),
        const InfoSumber(),
      ],
    );
  }
}
