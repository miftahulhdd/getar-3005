import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:getar_3005/models/gempa.dart';
import 'package:getar_3005/pages/detail_page.dart';
import 'package:getar_3005/providers/tersimpan_provider.dart';
import 'package:getar_3005/services/database_services.dart';
import 'package:getar_3005/widgets/gempa_tile.dart';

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

  testWidgets('DetailPage punya Hero magnitudo dan shakemap dengan tag gempa', (
    tester,
  ) async {
    await tester.pumpWidget(_bungkus(provider, DetailPage(gempa: _gempa)));

    // Tag harus sama dengan tag di daftar dan di kartu gempa terbaru.
    expect(
      find.byWidgetPredicate(
        (w) => w is Hero && w.tag == 'magnitudo-${_gempa.id}',
      ),
      findsOneWidget,
    );
    expect(
      find.byWidgetPredicate(
        (w) => w is Hero && w.tag == 'shakemap-${_gempa.id}',
      ),
      findsOneWidget,
    );
  });

  testWidgets('Hero: lingkaran magnitudo membesar saat pindah ke detail', (
    tester,
  ) async {
    await tester.pumpWidget(
      _bungkus(
        provider,
        Scaffold(
          body: Builder(
            builder: (context) => GempaTile(
              gempa: _gempa,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => DetailPage(gempa: _gempa),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    // Di daftar: lingkaran kecil (radius 20 = lebar 40).
    expect(tester.getSize(find.byType(CircleAvatar)).width, 40);

    await tester.tap(find.text('Dompu'));
    await tester.pump(); // mulai pindah halaman
    await tester.pump(const Duration(milliseconds: 100)); // di tengah animasi

    // Saat terbang, ukurannya di antara kecil (40) dan besar (80).
    final lebarTerbang = tester.getSize(find.byType(CircleAvatar).last).width;
    expect(lebarTerbang, greaterThan(40));
    expect(lebarTerbang, lessThan(80));

    await tester.pumpAndSettle();
    // Di detail: lingkaran besar (radius 40 = lebar 80).
    expect(tester.getSize(find.byType(CircleAvatar)).width, 80);
  });
}
