import 'package:flutter/material.dart';

import '../models/gempa.dart';

// Warna lingkaran magnitudo makin besar maka makin merah.
Color warnaMagnitudo(double m) {
  if (m >= 6.0) return Colors.red.shade700;
  if (m >= 5.0) return Colors.orange.shade700;
  return Colors.amber.shade700;
}

// Lingkaran berwarna berisi angka magnitudo.
// Dibungkus Hero supaya lingkaran ini "terbang" dari daftar ke halaman detail.
class LingkaranMagnitudo extends StatelessWidget {
  final Gempa gempa;
  final double radius;

  const LingkaranMagnitudo({super.key, required this.gempa, this.radius = 20});

  @override
  Widget build(BuildContext context) {
    final latar = warnaMagnitudo(gempa.magnitudo);
    // Latar terang (kuning/oranye) -> angka hitam, latar gelap (merah) -> putih,
    // supaya angka selalu kontras dan mudah dibaca (aksesibilitas).
    final warnaAngka =
        ThemeData.estimateBrightnessForColor(latar) == Brightness.dark
        ? Colors.white
        : Colors.black;

    return Hero(
      // Tag harus sama di halaman asal dan tujuan, dan unik di tiap halaman.
      tag: 'magnitudo-${gempa.id}',
      // Semantics: pembaca layar (TalkBack) menyebut "Magnitudo 3.8",
      // bukan hanya "3.8".
      child: Semantics(
        label: 'Magnitudo ${gempa.magnitudo.toStringAsFixed(1)}',
        excludeSemantics: true, // teks angka di dalamnya tidak dibaca dua kali
        child: CircleAvatar(
          radius: radius,
          backgroundColor: latar,
          foregroundColor: warnaAngka,
          child: Padding(
            padding: EdgeInsets.all(radius * 0.2),
            // FittedBox: angka mengecil sendiri kalau lingkarannya kecil
            // (misalnya saat Hero sedang terbang dari ukuran kecil ke besar).
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                gempa.magnitudo.toStringAsFixed(1),
                style: TextStyle(fontSize: radius * 0.75),
              ),
            ),
          ),
        ),
      ),
    );
  }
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
        leading: LingkaranMagnitudo(gempa: gempa),
        title: Text(gempa.wilayah),
        subtitle: Text(
          '${gempa.tanggal} • ${gempa.jam}\n'
          'Kedalaman ${gempa.kedalaman}',
        ),
        isThreeLine: true,
        // Material 3: kalau isThreeLine, leading & trailing menempel di atas.
        // center = lingkaran dan panah berada di tengah atas-bawah kartu.
        titleAlignment: ListTileTitleAlignment.center,
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}
