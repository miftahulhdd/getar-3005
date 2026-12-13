import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:getar_3005/pages/home_page.dart';
import 'package:getar_3005/providers/gempa_provider.dart';
import 'package:getar_3005/services/bmkg_services.dart';
import 'package:getar_3005/services/pengaturan_services.dart';

const _jsonDaftar = '''
{"Infogempa":{"gempa":[{"Tanggal":"12 Des 2026","Jam":"09:05:55 WIB",
 "DateTime":"2026-12-12T02:05:55+00:00","Lintang":"8.18 LS",
 "Bujur":"118.47 BT","Magnitude":"3.8","Kedalaman":"10 km",
 "Wilayah":"Dompu","Dirasakan":"III Bima"}]}}
''';

const _jsonTerbaru = '''
{"Infogempa":{"gempa":{"Tanggal":"12 Des 2026","Jam":"09:05:55 WIB",
 "DateTime":"2026-12-12T02:05:55+00:00","Lintang":"8.18 LS",
 "Bujur":"118.47 BT","Magnitude":"3.8","Kedalaman":"10 km",
 "Wilayah":"Dompu","Shakemap":"x.mmi.jpg"}}}
''';

Widget _bungkus(GempaProvider provider) {
  return ChangeNotifierProvider.value(
    value: provider,
    child: const MaterialApp(home: HomePage()),
  );
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('error: tampil pesan dan SATU tombol Coba lagi, lalu berhasil', (
    tester,
  ) async {
    // Internet "mati" dulu, lalu "nyala" setelah tombol Coba lagi ditekan.
    var internetNyala = false;
    final client = MockClient((request) async {
      // ClientException = error yang dilempar http saat koneksi gagal.
      if (!internetNyala) throw http.ClientException('koneksi gagal');
      if (request.url.path == '/publik/gempa') {
        return http.Response(_jsonTerbaru, 200);
      }
      return http.Response(_jsonDaftar, 200);
    });
    final provider = GempaProvider(
      BmkgService(client: client),
      PengaturanService(),
    );

    await provider.muatUlang();
    await tester.pumpWidget(_bungkus(provider));

    expect(find.text('Gagal terhubung ke server BMKG.'), findsOneWidget);
    expect(find.text('Coba lagi'), findsOneWidget);

    internetNyala = true;
    await tester.tap(find.text('Coba lagi'));
    await tester.pumpAndSettle();

    expect(find.text('Coba lagi'), findsNothing);
    expect(find.text('Dompu'), findsWidgets); // di kartu terbaru dan daftar
  });

  testWidgets('data: daftar gempa tampil dengan info sumber di bawah', (
    tester,
  ) async {
    final client = MockClient((request) async {
      if (request.url.path == '/publik/gempa') {
        return http.Response(_jsonTerbaru, 200);
      }
      return http.Response(_jsonDaftar, 200);
    });
    final provider = GempaProvider(
      BmkgService(client: client),
      PengaturanService(),
    );

    await provider.muatUlang();
    await tester.pumpWidget(_bungkus(provider));

    expect(find.text('GEMPA TERBARU'), findsOneWidget);
    expect(find.text('Menampilkan semua 1 gempa'), findsOneWidget);
    expect(find.textContaining('Sumber Data: BMKG'), findsOneWidget);
  });
}
