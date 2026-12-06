/// Satu data gempa dari BMKG.
class Gempa {
  final String tanggal; // "06 Des 2026"
  final String jam; // "13:03:18 WIB"
  final DateTime waktu; // dari "DateTime", dalam UTC
  final double magnitudo; // "5.1" -> 5.1
  final String kedalaman; // "595 km"
  final String lintang; // "6.25 LS"
  final String bujur; // "113.07 BT"
  final String wilayah;
  final String potensi;

  const Gempa({
    required this.tanggal,
    required this.jam,
    required this.waktu,
    required this.magnitudo,
    required this.kedalaman,
    required this.lintang,
    required this.bujur,
    required this.wilayah,
    required this.potensi,
  });

  /// Mengubah Map hasil JSON menjadi objek Gempa.
  factory Gempa.fromJson(Map<String, dynamic> json) {
    return Gempa(
      tanggal: json['Tanggal'] as String,
      jam: json['Jam'] as String,
      waktu: DateTime.parse(json['DateTime'] as String),
      magnitudo: double.tryParse(json['Magnitude'] as String) ?? 0,
      kedalaman: json['Kedalaman'] as String,
      lintang: json['Lintang'] as String,
      bujur: json['Bujur'] as String,
      wilayah: json['Wilayah'] as String,
      potensi: json['Potensi'] as String? ?? '-',
    );
  }

  /// Alamat gambar shakemap. Nama filenya = waktu WIB (UTC+7)
  /// dengan format yyyyMMddHHmmss, contoh: 20261206130318.mmi.jpg
  String get shakemapUrl {
    final wib = waktu.toUtc().add(const Duration(hours: 7));
    String dua(int n) => n.toString().padLeft(2, '0');
    final nama =
        '${wib.year}${dua(wib.month)}${dua(wib.day)}'
        '${dua(wib.hour)}${dua(wib.minute)}${dua(wib.second)}';
    return 'https://data.bmkg.go.id/DataMKG/TEWS/$nama.mmi.jpg';
  }
}