import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:getar_3005/models/gempa.dart';
import 'package:getar_3005/pages/detail_page.dart';
import 'package:getar_3005/providers/tersimpan_provider.dart';
import 'package:getar_3005/services/database_services.dart';

final _gempa = Gempa(
  tanggal: '12 Des 2026',
  jam: '09:05:55 WIB',
  waktu: DateTime.parse('2026-12-12T02:05:55+00:00'),
  magnitudo: 3.8,
  kedalaman: '10 km',
  lintang: '8.18 LS',
  bujur: '118.47 BT',
  wilayah: 'Dompu',
);

// Membungkus halaman dengan TersimpanProvider (database di memori).
Widget _bungkus(TersimpanProvider provider, Widget home) {
  return ChangeNotifierProvider.value(
    value: provider,
    child: MaterialApp(home: home),
  );
}

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  late TersimpanProvider provider;

  setUp(() async {
    await databaseFactory.deleteDatabase(inMemoryDatabasePath);
    provider = TersimpanProvider(DatabaseService(path: inMemoryDatabasePath));
  });

  testWidgets('ikon bookmark berganti dengan animasi setelah disimpan', (
    tester,
  ) async {
    await tester.pumpWidget(_bungkus(provider, DetailPage(gempa: _gempa)));
    expect(find.byIcon(Icons.bookmark_border), findsOneWidget);

    // runAsync: proses database sungguhan perlu waktu nyata.
    await tester.runAsync(() async {
      await tester.tap(find.byIcon(Icons.bookmark_border));
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));

    // Di tengah animasi, ikon lama (mengecil) dan baru (membesar) ada bersama.
    expect(find.byIcon(Icons.bookmark_border), findsOneWidget);
    expect(find.byIcon(Icons.bookmark), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.bookmark_border), findsNothing);
    expect(find.byIcon(Icons.bookmark), findsOneWidget);
    expect(provider.sudahDisimpan(_gempa), true);
  });
}
