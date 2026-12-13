import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:getar_3005/models/sumber_gempa.dart';
import 'package:getar_3005/providers/gempa_provider.dart';
import 'package:getar_3005/services/bmkg_services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:getar_3005/services/pengaturan_services.dart';

// Contoh body JSON palsu, bentuknya sama di gempaterkini.json dari BMKG.
const _jsonDaftar = '''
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

// Membuat JSON palsu gempa terbaru ("gempa" berupa object, bukan list).
String _jsonTerbaru(String dateTime, String shakemap) =>
    '''
{"Infogempa":{"gempa":{"Tanggal":"08 Des 2026","Jam":"12:56:01 WIB",
 "DateTime":"$dateTime","Lintang":"8.50 LS","Bujur":"116.20 BT",
 "Magnitude":"5.4","Kedalaman":"10 km","Wilayah":"Lombok",
 "Potensi":"Tidak berpotensi tsunami","Dirasakan":"III Lombok",
 "Shakemap":"$shakemap"}}}
''';

// Gempa terbaru ada di alamat dasar: https://www.bmkg.go.id/publik/gempa
bool _mintaGempaTerbaru(http.Request request) =>
    request.url.path == '/publik/gempa';

void main() {
  // shared_preferences palsu (kosong) untuk setiap test, tanpa HP.
  setUp(() => SharedPreferences.setMockInitialValues({}));
  // MockClient = client HTTP palsu, tidak memakai internet asli.
  // Jawabannya dibedakan berdasarkan file yang diminta.
  final clientSukses = MockClient((request) async {
    if (_mintaGempaTerbaru(request)) {
      return http.Response(
        _jsonTerbaru('2026-12-08T05:56:01+00:00', '20261208125837.mmi.jpg'),
        200,
      );
    }
    return http.Response(_jsonDaftar, 200);
  });

  final clientGagal = MockClient((request) async {
    return http.Response('Server error', 500);
  });

  test('service memanggil alamat BMKG yang baru', () async {
    final alamat = <String>[];
    final client = MockClient((request) async {
      alamat.add(request.url.toString());
      return http.Response(_jsonDaftar, 200);
    });
    final service = BmkgService(client: client);

    await service.ambilDaftarGempa(SumberGempa.dirasakan);
    await service.ambilDaftarGempa(SumberGempa.terkini);

    expect(alamat, [
      'https://www.bmkg.go.id/publik/gempa/dirasakan',
      'https://www.bmkg.go.id/publik/gempa/m5',
    ]);
  });

  test('ambilDaftarGempa mengubah JSON menjadi List<Gempa>', () async {
    final service = BmkgService(client: clientSukses);

    final hasil = await service.ambilDaftarGempa(SumberGempa.terkini);

    expect(hasil.length, 2);
    expect(hasil.first.magnitudo, 5.1);
  });

  test('statusCode bukan 200 melempar BmkgException', () async {
    final service = BmkgService(client: clientGagal);

    expect(
      service.ambilDaftarGempa(SumberGempa.dirasakan),
      throwsA(isA<BmkgException>()),
    );
  });

  test('ambilGempaTerbaru memakai nama Shakemap dari BMKG', () async {
    final service = BmkgService(client: clientSukses);

    final gempa = await service.ambilGempaTerbaru();

    expect(gempa.dirasakan, 'III Lombok');
    expect(gempa.shakemapUrl, 'https://cdn.bmkg.go.id/20261208125837.mmi.jpg');
  });

  test(
    'GempaProvider: default tanpa filter, lalu menyaring sesuai ambang',
    () async {
      final provider = GempaProvider(
        BmkgService(
          client: clientSukses,
        ), // clientGagal / client sesuai aslinya
        PengaturanService(),
      );

      await provider.muatGempa();
      expect(provider.ambang, isNull); // default: tidak ada filter
      expect(provider.gempaTersaring.length, 2);

      provider.ubahAmbang(6.0);
      expect(provider.gempaTersaring.length, 1);

      provider.ubahAmbang(null); // filter dimatikan lagi
      expect(provider.gempaTersaring.length, 2);
    },
  );

  test('GempaProvider menyimpan pesan error saat gagal', () async {
    final provider = GempaProvider(
      BmkgService(client: clientGagal), // clientGagal / client sesuai aslinya
      PengaturanService(),
    );

    await provider.muatGempa();

    expect(provider.pesanError, isNotNull);
    expect(provider.isLoading, false);
  });

  test('GempaProvider mendeteksi gempa baru dari autogempa', () async {
    // Isi autogempa palsu bisa diganti di tengah test.
    var isiAutogempa = _jsonTerbaru('2026-12-08T05:56:01+00:00', 'a.mmi.jpg');
    final client = MockClient((request) async {
      if (_mintaGempaTerbaru(request)) {
        return http.Response(isiAutogempa, 200);
      }
      return http.Response(_jsonDaftar, 200);
    });
    final provider = GempaProvider(
      BmkgService(client: client), // clientGagal / client sesuai aslinya
      PengaturanService(),
    );

    // Pengecekan pertama: belum dianggap "baru".
    await provider.cekGempaTerbaru();
    expect(provider.adaGempaBaru, false);

    // BMKG mengeluarkan gempa dengan waktu berbeda -> terdeteksi baru.
    isiAutogempa = _jsonTerbaru('2026-12-08T07:10:00+00:00', 'b.mmi.jpg');
    await provider.cekGempaTerbaru();
    expect(provider.adaGempaBaru, true);

    provider.tutupInfoGempaBaru();
    expect(provider.adaGempaBaru, false);
  });
}
