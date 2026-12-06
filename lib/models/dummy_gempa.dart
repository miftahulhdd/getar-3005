import 'gempa.dart';

// Data sementara, disalin dari gempaterkini.json BMKG.
// Nanti diganti dengan data asli dari API.
const List<Map<String, dynamic>> _dummyJson = [
  {
    'Tanggal': '06 Des 2026',
    'Jam': '13:03:18 WIB',
    'DateTime': '2026-12-06T06:03:18+00:00',
    'Lintang': '6.25 LS',
    'Bujur': '113.07 BT',
    'Magnitude': '5.1',
    'Kedalaman': '595 km',
    'Wilayah': '89 km TimurLaut BANGKALAN-JATIM',
    'Potensi': 'Tidak berpotensi tsunami',
  },
  {
    'Tanggal': '03 Des 2026',
    'Jam': '18:32:10 WIB',
    'DateTime': '2026-12-03T11:32:10+00:00',
    'Lintang': '8.37 LS',
    'Bujur': '121.40 BT',
    'Magnitude': '5.5',
    'Kedalaman': '10 km',
    'Wilayah': '35 km TimurLaut MBAY-NAGEKEO-NTT',
    'Potensi': 'Tidak berpotensi tsunami',
  },
  {
    'Tanggal': '03 Des 2026',
    'Jam': '03:07:16 WIB',
    'DateTime': '2026-12-02T20:07:16+00:00',
    'Lintang': '3.05 LU',
    'Bujur': '126.91 BT',
    'Magnitude': '5.2',
    'Kedalaman': '80 km',
    'Wilayah': '108 km Tenggara MELONGUANE-SULUT',
    'Potensi': 'Tidak berpotensi tsunami',
  },
];

final List<Gempa> dummyGempa = _dummyJson
    .map((json) => Gempa.fromJson(json))
    .toList();