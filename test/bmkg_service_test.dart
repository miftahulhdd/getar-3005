import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:getar_3005/providers/gempa_provider.dart';
import 'package:getar_3005/services/bmkg_services.dart';

// Contoh body JSON palsu, bentuknya sama di gempaterkini.json dari BMKG.
const _jsonPalsu = '''
{"Infogempa":{"gempa":[
  {"Tanggal":"06 Des 2026","Jam":"13:03:18 WIB",
   "DateTime":"2026-12-06T06:03:18+00:00","Lintang":"6.25 LS",
   "Bujur":"113.07 BT","Magnitude":"5.1","Kedalaman":"595 km",
   "Wilayah":"89 km TimurLaut BANGKALAN-JATIM",
   "Potensi":"Tidak berpotensi tsunami"},
  {"Tanggal":"03 Des 2026","Jam":"18:32:10 WIB",
   "DateTime":"2026-12-03T11:32:10+00:00","Lintang":"8.37 LS",
   "Bujur":"121.40 BT","Magnitude":"6.2","Kedalaman":"10 km",
   "Wilayah":"35 km TimurLaut MBAY-NAGEKEO-NTT",
   "Potensi":"Tidak berpotensi tsunami"}
]}}
''';

void main() {
  // MockClient = client HTTP palsu, tidak memakai internet asli.
  final clientSukses = MockClient((request) async {
    return http.Response(_jsonPalsu, 200);
  });

  final clientGagal = MockClient((request) async {
    return http.Response('Server error', 500);
  });

  test('ambilGempaTerkini mengubah JSON menjadi List<Gempa>', () async {
    final service = BmkgService(client: clientSukses);

    final hasil = await service.ambilGempaTerkini();

    expect(hasil.length, 2);
    expect(hasil.first.magnitudo, 5.1);
  });

  test('statusCode bukan 200 melempar BmkgException', () async {
    final service = BmkgService(client: clientGagal);

    expect(service.ambilGempaTerkini(), throwsA(isA<BmkgException>()));
  });

  test('GempaProvider menyaring gempa sesuai ambang', () async {
    final provider = GempaProvider(BmkgService(client: clientSukses));

    await provider.muatGempa();
    expect(provider.gempaTersaring.length, 2);

    provider.ubahAmbang(6.0);
    expect(provider.gempaTersaring.length, 1);
  });

  test('GempaProvider menyimpan pesan error saat gagal', () async {
    final provider = GempaProvider(BmkgService(client: clientGagal));

    await provider.muatGempa();

    expect(provider.pesanError, isNotNull);
    expect(provider.isLoading, false);
  });
}