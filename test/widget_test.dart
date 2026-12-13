import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:getar_3005/main.dart';
import 'package:getar_3005/services/auth_services.dart';

import 'auth_palsu.dart';

// GetarApp butuh AuthService (untuk gerbang login). Di test pakai yang palsu.
Widget _aplikasi() {
  return Provider<AuthService>.value(
    value: AuthPalsu(),
    child: const GetarApp(),
  );
}

void main() {
  testWidgets('Aplikasi dibuka di halaman login', (tester) async {
    await tester.pumpWidget(_aplikasi());
    await tester.pump(); // terima status login (belum login)

    expect(find.text('Getar'), findsOneWidget);
    expect(find.text('Masuk'), findsOneWidget);
  });

  testWidgets('Login dengan email kosong menampilkan pesan error', (
    tester,
  ) async {
    await tester.pumpWidget(_aplikasi());
    await tester.pump();

    await tester.tap(find.byType(FilledButton));
    await tester.pump(); // gambar ulang setelah validasi

    expect(find.text('Email wajib diisi'), findsOneWidget);
  });

  testWidgets('Halaman login menampilkan logo dari aset lokal', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(_aplikasi());
    await tester.pump();

    expect(
      find.image(const AssetImage('assets/images/logo.png')),
      findsOneWidget,
    );
    // Pembaca layar menyebut gambar ini sebagai "Logo Getar".
    expect(find.bySemanticsLabel('Logo Getar'), findsOneWidget);
    semantics.dispose();
  });
}
