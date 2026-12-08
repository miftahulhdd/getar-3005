import 'package:flutter/material.dart';

import '../models/gempa.dart';
import '../widgets/gempa_tile.dart';

class DetailPage extends StatelessWidget {
  final Gempa gempa; // diterima dari HomePage

  const DetailPage({super.key, required this.gempa});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Gempa')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: CircleAvatar(
              radius: 40,
              backgroundColor: warnaMagnitudo(gempa.magnitudo),
              foregroundColor: Colors.white,
              child: Text(
                gempa.magnitudo.toStringAsFixed(1),
                style: const TextStyle(fontSize: 28),
              ),
            ),
          ),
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
          ClipRRect(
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
                  child: const Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.image_not_supported, size: 48),
                      SizedBox(height: 8),
                      Text('Shakemap tidak tersedia'),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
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
