import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:getar_3005/pages/settings_page.dart';
import 'package:getar_3005/providers/gempa_provider.dart';
import 'package:getar_3005/services/auth_services.dart';
import 'package:getar_3005/services/bmkg_services.dart';
import 'package:getar_3005/services/pengaturan_services.dart';

import 'auth_palsu.dart';

// BMKG palsu: gempa terbarunya selalu sama (tidak ada gempa baru sungguhan).
GempaProvider _buatProvider() {
  final client = MockClient((request) async {
    if (request.url.path == '/publik/gempa') {
      return http.Response('''
{"Infogempa":{"gempa":{"Tanggal":"13 Des 2026","Jam":"10:00:00 WIB",
 "DateTime":"2026-12-13T03:00:00+00:00","Lintang":"1.00 LS",
 "Bujur":"100.00 BT","Magnitude":"5.0","Kedalaman":"10 km",
 "Wilayah":"Padang","Shakemap":"x.mmi.jpg"}}}
''', 200);
    }
    return http.Response('{"Infogempa":{"gempa":[]}}', 200);
  });
  return GempaProvider(BmkgService(client: client), PengaturanService());
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('simulasiGempaBaru memunculkan info gempa baru', () async {
    final provider = _buatProvider();

    // Gempa terbaru BMKG tidak berubah, jadi pengecekan ulang tidak "baru".
    await provider.cekGempaTerbaru();
    await provider.cekGempaTerbaru();
    expect(provider.adaGempaBaru, false);

    await provider.simulasiGempaBaru();
    expect(provider.adaGempaBaru, true);
    expect(provider.gempaTerbaru!.wilayah, 'Padang');
  });

  testWidgets('tombol simulasi di Pengaturan kembali ke halaman sebelumnya', (
    tester,
  ) async {
    final provider = _buatProvider();
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<AuthService>.value(value: AuthPalsu()),
          ChangeNotifierProvider.value(value: provider),
        ],
        child: MaterialApp(
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SettingsPage()),
              ),
              child: const Text('Buka pengaturan'),
            ),
          ),
        ),
      ),
    );
    await provider.cekGempaTerbaru(); // seolah aplikasi sudah berjalan

    await tester.tap(find.text('Buka pengaturan'));
    await tester.pumpAndSettle();

    // Test berjalan dalam mode debug, jadi tombolnya ada.
    await tester.tap(find.text('Simulasikan gempa baru'));
    await tester.pumpAndSettle();

    expect(find.text('Pengaturan'), findsNothing); // sudah kembali
    expect(provider.adaGempaBaru, true);
  });
}
