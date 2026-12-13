import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:getar_3005/models/gempa.dart';
import 'package:getar_3005/pages/tersimpan_page.dart';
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
  wilayah: 'Pusat gempa berada di laut 25 km barat daya Dompu',
);

// Selisih titik tengah (atas-bawah) lingkaran dengan titik tengah kartunya.
// 0 berarti lingkaran tepat di tengah.
double _selisihTengah(WidgetTester tester) {
  final kartu = tester.getRect(find.byType(ListTile));
  final lingkaran = tester.getRect(find.byType(CircleAvatar));
  return (lingkaran.center.dy - kartu.center.dy).abs();
}

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  late TersimpanProvider provider;

  // setUp berjalan dengan waktu nyata, jadi proses database aman di sini.
  setUp(() async {
    await databaseFactory.deleteDatabase(inMemoryDatabasePath);
    provider = TersimpanProvider(DatabaseService(path: inMemoryDatabasePath));
    await provider.simpan(_gempa);
  });

  testWidgets('GempaTile: lingkaran magnitudo di tengah atas-bawah kartu', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: GempaTile(gempa: _gempa, onTap: () {}),
        ),
      ),
    );

    expect(_selisihTengah(tester), lessThan(1));
  });

  testWidgets('TersimpanPage: lingkaran magnitudo di tengah atas-bawah kartu', (
    tester,
  ) async {
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: provider,
        child: const MaterialApp(home: TersimpanPage()),
      ),
    );

    expect(_selisihTengah(tester), lessThan(1));
  });
}
