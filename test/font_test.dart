import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:getar_3005/main.dart';
import 'package:getar_3005/services/auth_services.dart';

import 'auth_palsu.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'Font Plus Jakarta Sans terdaftar di pubspec dengan 3 ketebalan',
    () async {
      // FontManifest.json dibuat Flutter dari bagian "fonts:" di pubspec.yaml.
      final isi = await rootBundle.loadString('FontManifest.json');
      final daftar = jsonDecode(isi) as List<dynamic>;
      final font = daftar.firstWhere(
        (f) => f['family'] == 'Plus Jakarta Sans',
        orElse: () => null,
      );

      expect(
        font,
        isNotNull,
        reason: 'family Plus Jakarta Sans belum didaftarkan',
      );
      final file = (font['fonts'] as List).map((f) => f['asset']).toList();
      expect(file, [
        'assets/fonts/PlusJakartaSans-Regular.ttf',
        'assets/fonts/PlusJakartaSans-Medium.ttf',
        'assets/fonts/PlusJakartaSans-Bold.ttf',
      ]);

      // Pastikan file .ttf-nya benar-benar ikut terbungkus.
      for (final f in file) {
        final data = await rootBundle.load(f as String);
        expect(data.lengthInBytes, greaterThan(0));
      }
    },
  );

  testWidgets('Tema aplikasi memakai font Plus Jakarta Sans', (tester) async {
    await tester.pumpWidget(
      Provider<AuthService>.value(value: AuthPalsu(), child: const GetarApp()),
    );
    await tester.pump(); // terima status login (belum login)

    final tema = Theme.of(tester.element(find.text('Getar')));
    expect(tema.textTheme.bodyMedium!.fontFamily, 'Plus Jakarta Sans');
    expect(tema.textTheme.headlineLarge!.fontFamily, 'Plus Jakarta Sans');
  });
}
