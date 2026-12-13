import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/gempa_tersimpan.dart';

// Semua urusan SQLite ada di sini, terpisah dari widget.
class DatabaseService {
  static const _namaTabel = 'gempa_tersimpan';

  // path boleh diisi dari luar (dipakai saat test: database di memori).
  // Kalau tidak diisi, pakai file "getar.db" di folder database aplikasi.
  final String? _pathKhusus;

  DatabaseService({String? path}) : _pathKhusus = path;

  Database? _db; // dibuka sekali, lalu dipakai ulang

  Future<Database> get _database async {
    final sudahTerbuka = _db;
    if (sudahTerbuka != null) return sudahTerbuka;

    final path = _pathKhusus ?? join(await getDatabasesPath(), 'getar.db');
    final db = await openDatabase(
      path,
      version: 1,
      // onCreate hanya jalan sekali: saat file database belum ada.
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $_namaTabel (
            id TEXT PRIMARY KEY,
            tanggal TEXT NOT NULL,
            jam TEXT NOT NULL,
            waktu TEXT NOT NULL,
            magnitudo REAL NOT NULL,
            kedalaman TEXT NOT NULL,
            lintang TEXT NOT NULL,
            bujur TEXT NOT NULL,
            wilayah TEXT NOT NULL,
            potensi TEXT,
            dirasakan TEXT,
            shakemap TEXT,
            catatan TEXT,
            disimpan_pada TEXT NOT NULL
          )
        ''');
      },
    );
    _db = db;
    return db;
  }

  // TAMPIL: semua gempa tersimpan, yang terakhir disimpan paling atas.
  Future<List<GempaTersimpan>> ambilSemua() async {
    final db = await _database;
    final rows = await db.query(_namaTabel, orderBy: 'disimpan_pada DESC');
    return rows.map((row) => GempaTersimpan.fromMap(row)).toList();
  }

  // TAMBAH: kalau id sudah ada, data lama diganti (replace).
  Future<void> simpan(GempaTersimpan item) async {
    final db = await _database;
    await db.insert(
      _namaTabel,
      item.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // UBAH: hanya kolom catatan. Tanda ? diisi oleh whereArgs (aman).
  Future<void> ubahCatatan(String id, String? catatan) async {
    final db = await _database;
    await db.update(
      _namaTabel,
      {'catatan': catatan},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // HAPUS satu gempa berdasarkan id.
  Future<void> hapus(String id) async {
    final db = await _database;
    await db.delete(_namaTabel, where: 'id = ?', whereArgs: [id]);
  }
}
