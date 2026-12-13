import 'gempa.dart';

// Satu baris di tabel SQLite "gempa_tersimpan":
// data gempanya + catatan pribadi (opsional) + kapan disimpan.
class GempaTersimpan {
  final Gempa gempa;
  final String? catatan; // null = belum ada catatan
  final DateTime disimpanPada;

  const GempaTersimpan({
    required this.gempa,
    this.catatan,
    required this.disimpanPada,
  });

  // Objek -> Map, untuk ditulis ke SQLite (key = nama kolom).
  Map<String, Object?> toMap() {
    return {
      'id': gempa.id,
      'tanggal': gempa.tanggal,
      'jam': gempa.jam,
      'waktu': gempa.waktu.toUtc().toIso8601String(),
      'magnitudo': gempa.magnitudo,
      'kedalaman': gempa.kedalaman,
      'lintang': gempa.lintang,
      'bujur': gempa.bujur,
      'wilayah': gempa.wilayah,
      'potensi': gempa.potensi,
      'dirasakan': gempa.dirasakan,
      'shakemap': gempa.shakemap,
      'catatan': catatan,
      'disimpan_pada': disimpanPada.toIso8601String(),
    };
  }

  // Map dari SQLite -> objek.
  factory GempaTersimpan.fromMap(Map<String, Object?> map) {
    return GempaTersimpan(
      gempa: Gempa(
        tanggal: map['tanggal'] as String,
        jam: map['jam'] as String,
        waktu: DateTime.parse(map['waktu'] as String),
        magnitudo: (map['magnitudo'] as num).toDouble(),
        kedalaman: map['kedalaman'] as String,
        lintang: map['lintang'] as String,
        bujur: map['bujur'] as String,
        wilayah: map['wilayah'] as String,
        potensi: map['potensi'] as String?,
        dirasakan: map['dirasakan'] as String?,
        shakemap: map['shakemap'] as String?,
      ),
      catatan: map['catatan'] as String?,
      disimpanPada: DateTime.parse(map['disimpan_pada'] as String),
    );
  }
}
