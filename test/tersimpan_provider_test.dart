import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:getar_3005/models/gempa.dart';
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
  wilayah: 'Pusat gempa berada di laut 39 km utara Dompu',
  dirasakan: 'III Bima',
);

void main() {
  // Pakai SQLite versi komputer (ffi) dengan database di memori,
  // jadi test tidak butuh HP dan tidak meninggalkan file.
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  late DatabaseService db;

  setUp(() async {
    // Database baru yang kosong untuk setiap test.
    await databaseFactory.deleteDatabase(inMemoryDatabasePath);
    db = DatabaseService(path: inMemoryDatabasePath);
  });

  test('simpan lalu tampil: gempa muncul di daftar', () async {
    final provider = TersimpanProvider(db);

    await provider.simpan(_gempa);

    expect(provider.daftar.length, 1);
    expect(provider.sudahDisimpan(_gempa), true);
    expect(provider.daftar.first.catatan, isNull); // catatan opsional
  });

  test('catatan bisa ditambahkan belakangan', () async {
    final provider = TersimpanProvider(db);
    await provider.simpan(_gempa);

    await provider.ubahCatatan(_gempa, '  Terasa di kos  ');
    expect(provider.daftar.first.catatan, 'Terasa di kos');

    await provider.ubahCatatan(_gempa, '   '); // kosong = hapus catatan
    expect(provider.daftar.first.catatan, isNull);
  });

  test('hapus: gempa hilang dari daftar dan dari database', () async {
    final provider = TersimpanProvider(db);
    await provider.simpan(_gempa);

    await provider.hapus(_gempa);

    expect(provider.daftar, isEmpty);
    expect(await db.ambilSemua(), isEmpty);
  });

  test(
    'data tetap ada saat provider dibuat ulang (seperti buka ulang app)',
    () async {
      await TersimpanProvider(db).simpan(_gempa);

      final providerBaru = TersimpanProvider(db);
      await providerBaru.muat();

      expect(providerBaru.daftar.single.gempa.wilayah, _gempa.wilayah);
      expect(providerBaru.daftar.single.gempa.magnitudo, 3.8);
    },
  );
}
