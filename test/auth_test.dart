import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:getar_3005/providers/gempa_provider.dart';
import 'package:getar_3005/services/auth_services.dart';
import 'package:getar_3005/services/bmkg_services.dart';
import 'package:getar_3005/services/pengaturan_services.dart';
import 'package:getar_3005/widgets/gerbang_login.dart';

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

// Aplikasi lengkap dengan gerbang login, auth palsu, dan API palsu.
Future<Widget> _aplikasi(AuthPalsu auth) async {
  final client = MockClient((request) async {
    if (request.url.path == '/publik/gempa') {
      return http.Response(_jsonTerbaru, 200);
    }
    return http.Response(_jsonDaftar, 200);
  });
  final gempa = GempaProvider(BmkgService(client: client), PengaturanService());
  await gempa.muatUlang();

  return MultiProvider(
    providers: [
      Provider<AuthService>.value(value: auth),
      ChangeNotifierProvider.value(value: gempa),
    ],
    child: const MaterialApp(home: GerbangLogin()),
  );
}

Future<void> _isiForm(WidgetTester tester, String email, String pass) async {
  await tester.enterText(find.widgetWithText(TextFormField, 'Email'), email);
  await tester.enterText(find.widgetWithText(TextFormField, 'Password'), pass);
}

void main() {
  // ---------- Unit test: terjemahan kode error ----------
  group('pesanErrorAuth', () {
    test('kode Firebase diubah jadi kalimat bahasa Indonesia', () {
      expect(
        pesanErrorAuth('invalid-credential'),
        'Email atau password kamu salah, cek lagi ya.',
      );
      expect(
        pesanErrorAuth('wrong-password'),
        'Email atau password kamu salah, cek lagi ya.',
      );
      expect(
        pesanErrorAuth('email-already-in-use'),
        'Email ini udah kedaftar. Login aja ya.',
      );
      expect(
        pesanErrorAuth('network-request-failed'),
        'Ga ada koneksi internet.',
      );
    });

    test('kode yang tidak dikenal tetap punya pesan umum', () {
      expect(pesanErrorAuth('kode-aneh'), 'Ada yang salah, coba lagi ya.');
    });
  });

  // ---------- Widget test: gerbang login ----------
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('belum login: gerbang menampilkan LoginPage, bukan Home', (
    tester,
  ) async {
    await tester.pumpWidget(await _aplikasi(AuthPalsu()));
    await tester.pump(); // terima status pertama dari stream

    expect(find.text('Masuk'), findsOneWidget);
    expect(find.text('Getar.'), findsNothing); // judul AppBar Home
  });

  testWidgets('password salah: tampil pesan error yang mudah dimengerti', (
    tester,
  ) async {
    final auth = AuthPalsu(akun: {'uji@getar.id': 'rahasia123'});
    await tester.pumpWidget(await _aplikasi(auth));
    await tester.pump();

    await _isiForm(tester, 'uji@getar.id', 'salahsalah');
    await tester.tap(find.widgetWithText(FilledButton, 'Masuk'));
    await tester.pumpAndSettle();

    expect(
      find.text('Email atau password kamu salah, cek lagi ya.'),
      findsOneWidget,
    );
    expect(find.text('Getar.'), findsNothing);
  });

  testWidgets('login berhasil masuk Home, lalu Keluar kembali ke LoginPage', (
    tester,
  ) async {
    final auth = AuthPalsu(akun: {'uji@getar.id': 'rahasia123'});
    await tester.pumpWidget(await _aplikasi(auth));
    await tester.pump();

    await _isiForm(tester, 'uji@getar.id', 'rahasia123');
    await tester.tap(find.widgetWithText(FilledButton, 'Masuk'));
    await tester.pumpAndSettle();

    // Gerbang otomatis pindah ke Home tanpa Navigator.
    expect(find.text('Getar.'), findsOneWidget);

    // Buka Pengaturan: email akun tampil.
    await tester.tap(find.byIcon(Icons.settings));
    await tester.pumpAndSettle();
    expect(find.text('uji@getar.id'), findsOneWidget);

    await tester.tap(find.text('Keluar'));
    await tester.pumpAndSettle();

    expect(find.text('Masuk'), findsOneWidget);
    expect(find.text('Pengaturan'), findsNothing);
    expect(auth.penggunaSekarang, isNull);
  });

  testWidgets('daftar: password ulang harus sama, lalu akun baru masuk Home', (
    tester,
  ) async {
    final auth = AuthPalsu();
    await tester.pumpWidget(await _aplikasi(auth));
    await tester.pump();

    await tester.tap(find.text('Belum punya akun? Daftar'));
    await tester.pump();

    await _isiForm(tester, 'baru@getar.id', 'rahasia123');
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Ulangi password'),
      'beda123',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Daftar'));
    await tester.pump();
    expect(find.text('Passwordnya ga sama'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Ulangi password'),
      'rahasia123',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Daftar'));
    await tester.pumpAndSettle();

    expect(auth.akun['baru@getar.id'], 'rahasia123');
    expect(find.text('Getar.'), findsOneWidget);
  });
}
