import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/gempa.dart';
import '../providers/tersimpan_provider.dart';
import '../widgets/gempa_tile.dart';
import '../widgets/snackbar_singkat.dart';
import '../widgets/info_sumber.dart';

class DetailPage extends StatelessWidget {
  final Gempa gempa; // diterima dari HomePage

  const DetailPage({super.key, required this.gempa});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Gempa'),
        actions: [
          // watch: ikon berubah (isi/kosong) setelah disimpan/dihapus.
          if (context.watch<TersimpanProvider>().sudahDisimpan(gempa))
            IconButton(
              icon: const Icon(Icons.bookmark),
              tooltip: 'Hapus dari Tersimpan',
              onPressed: () => _hapus(context),
            )
          else
            IconButton(
              icon: const Icon(Icons.bookmark_border),
              tooltip: 'Simpan gempa',
              onPressed: () => _simpan(context),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Hero: lingkaran ini "mendarat" dari lingkaran kecil di daftar.
          Center(child: LingkaranMagnitudo(gempa: gempa, radius: 40)),
          const SizedBox(height: 12),
          Text(
            gempa.wilayah,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          _baris(
            Icons.calendar_today,
            'Waktu',
            '${gempa.tanggal}, ${gempa.jam}',
          ),
          _baris(Icons.vertical_align_bottom, 'Kedalaman', gempa.kedalaman),
          _baris(Icons.place, 'Koordinat', '${gempa.lintang}, ${gempa.bujur}'),
          // Baris ini hanya muncul kalau datanya ada (not null).
          if (gempa.potensi != null)
            _baris(Icons.tsunami, 'Potensi', gempa.potensi!),
          if (gempa.dirasakan != null)
            _baris(Icons.people, 'Dirasakan', gempa.dirasakan!),
          const SizedBox(height: 16),
          Text(
            'Peta Guncangan (Shakemap)',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          // Hero: gambar "mendarat" dari shakemap kecil di kartu gempa terbaru.
          Hero(
            tag: 'shakemap-${gempa.id}',
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                gempa.shakemapUrl,
                // Ditampilkan selama gambar masih di dw.
                loadingBuilder: (context, child, progress) {
                  if (progress == null) return child; // selesai
                  return const SizedBox(
                    height: 200,
                    child: Center(child: CircularProgressIndicator()),
                  );
                },
                // Ditampilkan kalau gambar gagal di load.
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    height: 200,
                    color: Colors.grey.shade200,
                    alignment: Alignment.center,
                    // FittedBox: isi mengecil saat Hero terbang dari kotak
                    // kecil, supaya tidak meluber (overflow).
                    child: const FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Column(
                        children: [
                          Icon(Icons.image_not_supported, size: 48),
                          SizedBox(height: 8),
                          Text('Shakemap belum tersedia'),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 16),
          const InfoSumber(), // hak cipta + sumber data, paling bawah
        ],
      ),
    );
  }

  Future<void> _simpan(BuildContext context) async {
    await context.read<TersimpanProvider>().simpan(gempa);
    if (!context.mounted) return;

    tampilkanPesan(context, 'Gempa disimpan');
  }

  Future<void> _hapus(BuildContext context) async {
    await context.read<TersimpanProvider>().hapus(gempa);
    if (!context.mounted) return;

    tampilkanPesan(context, 'Dihapus dari Tersimpan');
  }

  // Widget kecil untuk satu baris informasi.
  Widget _baris(IconData ikon, String label, String nilai) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(ikon),
      title: Text(label),
      subtitle: Text(nilai),
    );
  }
}
