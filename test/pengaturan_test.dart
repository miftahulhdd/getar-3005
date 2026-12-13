import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:getar_3005/models/sumber_gempa.dart';
import 'package:getar_3005/providers/gempa_provider.dart';
import 'package:getar_3005/services/bmkg_services.dart';
import 'package:getar_3005/services/pengaturan_services.dart';

// JSON palsu gempa terbaru dengan waktu tertentu.
String _jsonTerbaru(String dateTime) =>
    '''
{"Infogempa":{"gempa":{"Tanggal":"13 Des 2026","Jam":"10:00:00 WIB",
 "DateTime":"$dateTime","Lintang":"1.00 LS","Bujur":"100.00 BT",
 "Magnitude":"5.0","Kedalaman":"10 km","Wilayah":"Padang",
 "Shakemap":"x.mmi.jpg"}}}
''';

GempaProvider _buatProvider() {
  final client = MockClient((request) async {
    // Alamat dasar = gempa terbaru (object), selain itu = daftar (list kosong).
    if (request.url.path == '/publik/gempa') {
      return http.Response(_jsonTerbaru('2026-12-13T03:00:00+00:00'), 200);
    }
    return http.Response('{"Infogempa":{"gempa":[]}}', 200);
  });
  return GempaProvider(BmkgService(client: client), PengaturanService());
}

void main() {
  test('pengaturan dari kunjungan sebelumnya dibaca kembali', () async {
    // Seolah-olah pengguna dulu memilih M5+ dan filter M ≥ 5.0.
    SharedPreferences.setMockInitialValues({
      PengaturanService.kunciAmbang: 5.0,
      PengaturanService.kunciSumber: 'terkini',
    });
    final provider = _buatProvider();

    await provider.muatPengaturan();

    expect(provider.ambang, 5.0);
    expect(provider.sumber, SumberGempa.terkini);
  });

  test('mengubah filter ikut tersimpan, null menghapusnya', () async {
    SharedPreferences.setMockInitialValues({});
    final provider = _buatProvider();
    final pengaturan = PengaturanService();

    provider.ubahAmbang(4.0);
    await Future<void>.delayed(Duration.zero); // tunggu proses simpan
    expect(await pengaturan.ambilAmbang(), 4.0);

    provider.ubahAmbang(null);
    await Future<void>.delayed(Duration.zero);
    expect(await pengaturan.ambilAmbang(), isNull);
  });

  test('gempa yang terjadi saat aplikasi ditutup terdeteksi baru', () async {
    // Terakhir kali dibuka, gempa terbarunya berbeda (lebih lama).
    SharedPreferences.setMockInitialValues({
      PengaturanService.kunciGempaTerakhir: '2026-12-10T00:00:00.000Z',
    });
    final provider = _buatProvider();
    await provider.muatPengaturan();

    await provider.cekGempaTerbaru();

    expect(provider.adaGempaBaru, true);
  });
}
