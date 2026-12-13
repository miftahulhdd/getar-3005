import 'package:flutter/material.dart';

import '../models/gempa.dart';

/// Kartu besar di atas daftar, berisi gempa paling baru (autogempa.json).
class KartuGempaTerbaru extends StatelessWidget {
  final Gempa gempa;
  final VoidCallback onTap;

  const KartuGempaTerbaru({
    super.key,
    required this.gempa,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;

    return Card(
      margin: const EdgeInsets.fromLTRB(12, 12, 12, 4),
      color: Theme.of(context).colorScheme.primaryContainer,
      clipBehavior: Clip.antiAlias, // efek tekan (InkWell) ikut melengkung
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // Gambar shakemap kecil. Hero: terbang ke gambar besar di detail.
              Hero(
                tag: 'shakemap-${gempa.id}', // sama persis dengan di DetailPage
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: SizedBox(
                    width: 80,
                    height: 80,
                    child: Image.network(
                      gempa.shakemapUrl,
                      // Dibacakan pembaca layar sebagai pengganti gambar.
                      semanticLabel: 'Peta guncangan gempa ${gempa.wilayah}',
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, progress) {
                        if (progress == null) return child;
                        return const Center(child: CircularProgressIndicator());
                      },
                      errorBuilder: (context, error, stackTrace) {
                        return const Icon(Icons.map_outlined, size: 40);
                      },
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'GEMPA TERBARU',
                      style: teks.labelSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'M ${gempa.magnitudo.toStringAsFixed(1)} • '
                      '${gempa.kedalaman}',
                      style: teks.titleMedium,
                    ),
                    Text(
                      gempa.wilayah,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      '${gempa.tanggal}, ${gempa.jam}',
                      style: teks.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
