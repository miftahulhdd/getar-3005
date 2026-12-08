import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:getar_3005/main.dart';

void main() {
  testWidgets('Aplikasi dibuka di halaman login', (tester) async {
    await tester.pumpWidget(const GetarApp());

    expect(find.text('Getar'), findsOneWidget);
    expect(find.text('Masuk'), findsOneWidget);
  });

  testWidgets('Login dengan email kosong menampilkan pesan error', (
    tester,
  ) async {
    await tester.pumpWidget(const GetarApp());

    await tester.tap(find.byType(FilledButton));
    await tester.pump(); // gambar ulang setelah validasi

    expect(find.text('Email wajib diisi'), findsOneWidget);
  });
}
