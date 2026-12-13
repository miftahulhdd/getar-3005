class Gempa {
  final String tanggal; // "06 Des 2026"
  final String jam; // "13:03:18 WIB"
  final DateTime waktu; // dari "DateTime", dalam UTC
  final double magnitudo; // "5.1" -> 5.1
  final String kedalaman; // "595 km"
  final String lintang; // "6.25 LS"
  final String bujur; // "113.07 BT"
  final String wilayah;

  // Field opsional (boleh null), karena tidak semua endpoint punya:
  final String? potensi; // ada di gempaterkini & autogempa
  final String? dirasakan; // ada di gempadirasakan & autogempa
  final String? shakemap; // hanya di autogempa, "20261208125837.mmi.jpg"

  const Gempa({
    required this.tanggal,
    required this.jam,
    required this.waktu,
    required this.magnitudo,
    required this.kedalaman,
    required this.lintang,
    required this.bujur,
    required this.wilayah,
    this.potensi,
    this.dirasakan,
    this.shakemap,
  });

  // Penanda unik satu gempa: waktu kejadian (UTC) dalam format ISO 8601,
  // contoh "2026-12-12T11:20:37.000Z". Dipakai di SQLite dan pengaturan.
  String get id => waktu.toUtc().toIso8601String();

  // Mengubah Map hasil JSON menjadi objek Gempa.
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
      potensi: _isiAtauNull(json['Potensi']),
      dirasakan: _isiAtauNull(json['Dirasakan']),
      shakemap: _isiAtauNull(json['Shakemap']),
    );
  }

  // BMKG kadang mengirim teks kosong, misalnya "Dirasakan": "".
  // Teks kosong dianggap sama dengan tidak ada (null).
  static String? _isiAtauNull(Object? nilai) {
    final teks = nilai as String?;
    if (teks == null || teks.trim().isEmpty) return null;
    return teks;
  }

  // Alamat gambar shakemap: https://cdn.bmkg.go.id/{Shakemap}
  String get shakemapUrl {
    const base = 'https://cdn.bmkg.go.id';

    // 1. Kalau BMKG memberi nama filenya (hanya gempa terbaru), pakai itu.
    if (shakemap != null) return '$base/$shakemap';

    // 2. Kalau tidak, tebak dari waktu gempa (WIB): yyyyMMddHHmmss.mmi.jpg
    //    Untuk gempa "Dirasakan" tebakan ini cocok. Untuk M5+ sering
    //    meleset karena peta dibuat beberapa menit setelah gempa,
    //    dan kalau meleset, errorBuilder yang menangani.
    final wib = waktu.toUtc().add(const Duration(hours: 7));
    String dua(int n) => n.toString().padLeft(2, '0');
    final nama =
        '${wib.year}${dua(wib.month)}${dua(wib.day)}'
        '${dua(wib.hour)}${dua(wib.minute)}${dua(wib.second)}';
    return '$base/$nama.mmi.jpg';
  }
}
