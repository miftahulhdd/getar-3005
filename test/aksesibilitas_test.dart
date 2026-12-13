import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:getar_3005/models/gempa.dart';
import 'package:getar_3005/pages/detail_page.dart';
import 'package:getar_3005/pages/home_page.dart';
import 'package:getar_3005/pages/login_page.dart';
import 'package:getar_3005/pages/settings_page.dart';
import 'package:getar_3005/pages/tersimpan_page.dart';
import 'package:getar_3005/providers/gempa_provider.dart';
import 'package:getar_3005/providers/tersimpan_provider.dart';
import 'package:getar_3005/services/auth_services.dart';
import 'package:getar_3005/services/bmkg_services.dart';
import 'package:getar_3005/services/database_services.dart';
import 'package:getar_3005/services/pengaturan_services.dart';
import 'package:getar_3005/widgets/gempa_tile.dart';

import 'auth_palsu.dart';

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

Gempa _gempa(double magnitudo) => Gempa(
  tanggal: '12 Des 2026',
  jam: '09:05:55 WIB',
  waktu: DateTime.parse('2026-12-12T02:05:55+00:00'),
  magnitudo: magnitudo,
  kedalaman: '10 km',
  lintang: '8.18 LS',
  bujur: '118.47 BT',
  wilayah: 'Dompu',
);

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  late TersimpanProvider tersimpan;
  late GempaProvider gempa;

  // setUp berjalan dengan waktu nyata, jadi proses database aman di sini.
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await databaseFactory.deleteDatabase(inMemoryDatabasePath);
    tersimpan = TersimpanProvider(DatabaseService(path: inMemoryDatabasePath));
    await tersimpan.simpan(_gempa(3.8));

    final client = MockClient((request) async {
      if (request.url.path == '/publik/gempa') {
        return http.Response(_jsonTerbaru, 200);
      }
      return http.Response(_jsonDaftar, 200);
    });
    gempa = GempaProvider(BmkgService(client: client), PengaturanService());
    await gempa.muatUlang();
  });

  Widget bungkus(Widget halaman) {
    return MultiProvider(
      providers: [
        Provider<AuthService>.value(value: AuthPalsu()),
        ChangeNotifierProvider.value(value: gempa),
        ChangeNotifierProvider.value(value: tersimpan),
      ],
      child: MaterialApp(home: halaman),
    );
  }

  // Tiga pedoman aksesibilitas bawaan Flutter:
  // 1. tombol cukup besar disentuh (minimal 48x48),
  // 2. tombol punya label untuk pembaca layar,
  // 3. warna teks cukup kontras dengan latarnya (standar WCAG).
  Future<void> cekPedoman(WidgetTester tester) async {
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
  }

  final halaman = <String, Widget Function()>{
    'Login': () => const LoginPage(),
    'Home': () => const HomePage(),
    'Detail': () => DetailPage(gempa: _gempa(3.8)),
    'Tersimpan': () => const TersimpanPage(),
    'Pengaturan': () => const SettingsPage(),
  };

  for (final h in halaman.entries) {
    testWidgets('${h.key}: memenuhi pedoman aksesibilitas', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(bungkus(h.value()));
      await tester.pump();

      await cekPedoman(tester);
      semantics.dispose();
    });
  }

  testWidgets('angka magnitudo kontras untuk semua warna lingkaran', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              // kuning (< 5), oranye (5 - 6), merah (>= 6)
              for (final m in [3.8, 5.2, 6.5])
                LingkaranMagnitudo(gempa: _gempa(m), radius: 40),
            ],
          ),
        ),
      ),
    );

    await expectLater(tester, meetsGuideline(textContrastGuideline));
    semantics.dispose();
  });

  testWidgets('pembaca layar menyebut "Magnitudo 3.8", bukan hanya angka', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(bungkus(DetailPage(gempa: _gempa(3.8))));

    expect(find.bySemanticsLabel('Magnitudo 3.8'), findsOneWidget);
    expect(find.bySemanticsLabel('Peta guncangan gempa Dompu'), findsOneWidget);
    semantics.dispose();
  });
}
