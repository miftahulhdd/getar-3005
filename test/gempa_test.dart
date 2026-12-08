import 'package:flutter_test/flutter_test.dart';

import 'package:getar_3005/models/gempa.dart';

void main() {
  final contohJson = {
    'Tanggal': '06 Des 2026',
    'Jam': '13:03:18 WIB',
    'DateTime': '2026-12-06T06:03:18+00:00',
    'Lintang': '6.25 LS',
    'Bujur': '113.07 BT',
    'Magnitude': '5.1',
    'Kedalaman': '595 km',
    'Wilayah': '89 km TimurLaut BANGKALAN-JATIM',
    'Potensi': 'Tidak berpotensi tsunami',
  };

  test('fromJson mengubah Magnitude String menjadi double', () {
    final gempa = Gempa.fromJson(contohJson);

    expect(gempa.magnitudo, 5.1);
    expect(gempa.wilayah, '89 km TimurLaut BANGKALAN-JATIM');
  });

  test('shakemapUrl memakai waktu WIB', () {
    final gempa = Gempa.fromJson(contohJson);

    expect(
      gempa.shakemapUrl,
      'https://data.bmkg.go.id/DataMKG/TEWS/20261206130318.mmi.jpg',
    );
  });

  test('shakemapUrl memakai field Shakemap kalau ada', () {
    final gempa = Gempa.fromJson({
      ...contohJson,
      'Shakemap': '20261208125837.mmi.jpg',
    });

    expect(
      gempa.shakemapUrl,
      'https://data.bmkg.go.id/DataMKG/TEWS/20261208125837.mmi.jpg',
    );
  });
}
