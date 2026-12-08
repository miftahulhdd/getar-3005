import 'package:flutter/material.dart';

import '../models/gempa.dart';

// Warna lingkaran magnitudo makin besar maka makin merah.
Color warnaMagnitudo(double m) {
  if (m >= 6.0) return Colors.red.shade700;
  if (m >= 5.0) return Colors.orange.shade700;
  return Colors.amber.shade700;
}

// Satu baris gempa di list.
class GempaTile extends StatelessWidget {
  final Gempa gempa;
  final VoidCallback onTap;

  const GempaTile({super.key, required this.gempa, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: warnaMagnitudo(gempa.magnitudo),
          foregroundColor: Colors.white,
          child: Text(gempa.magnitudo.toStringAsFixed(1)),
        ),
        title: Text(gempa.wilayah),
        subtitle: Text(
          '${gempa.tanggal} • ${gempa.jam}\n'
          'Kedalaman ${gempa.kedalaman}',
        ),
        isThreeLine: true,
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}
