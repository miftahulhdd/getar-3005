import 'package:flutter/material.dart';

// Tulisan kecil di bagian paling bawah halaman: hak cipta + sumber data.
class InfoSumber extends StatelessWidget {
  const InfoSumber({super.key});

  @override
  Widget build(BuildContext context) {
    // Ambil gaya teks kecil dari tema, lalu beri warna abu-abu yang lembut.
    final gaya = Theme.of(context).textTheme.bodySmall?.copyWith(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Column(
        children: [
          Text('Copyright © @miftahulhdd', style: gaya),
          const SizedBox(height: 2),
          Text(
            'Sumber Data: BMKG (Badan Meteorologi, Klimatologi, dan Geofisika) '
            'bmkg.go.id',
            textAlign: TextAlign.center,
            style: gaya,
          ),
        ],
      ),
    );
  }
}
