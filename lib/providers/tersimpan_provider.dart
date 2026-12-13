import 'package:flutter/foundation.dart';

import '../models/gempa.dart';
import '../models/gempa_tersimpan.dart';
import '../services/database_services.dart';

// State bersama: daftar gempa tersimpan (SQLite).
// Dipakai di DetailPage (tombol simpan) dan TersimpanPage (daftar).
class TersimpanProvider extends ChangeNotifier {
  final DatabaseService _db;

  TersimpanProvider(this._db);

  List<GempaTersimpan> _daftar = [];
  bool _isLoading = false;

  List<GempaTersimpan> get daftar => _daftar;
  bool get isLoading => _isLoading;

  // Apakah gempa ini sudah ada di daftar tersimpan?
  bool sudahDisimpan(Gempa gempa) =>
      _daftar.any((item) => item.gempa.id == gempa.id);

  // Baca semua data dari SQLite.
  Future<void> muat() async {
    _isLoading = true;
    notifyListeners();

    _daftar = await _db.ambilSemua();

    _isLoading = false;
    notifyListeners();
  }

  // Simpan langsung, tanpa catatan.
  Future<void> simpan(Gempa gempa) async {
    await _db.simpan(
      GempaTersimpan(gempa: gempa, disimpanPada: DateTime.now()),
    );
    await muat();
  }

  Future<void> hapus(Gempa gempa) async {
    // Hapus dari list dulu lalu beri tahu UI SEKARANG juga.
    // Dismissible (swipe) mewajibkan item langsung hilang dari daftar.
    _daftar = _daftar.where((item) => item.gempa.id != gempa.id).toList();
    notifyListeners();

    await _db.hapus(gempa.id);
  }

  // Catatan kosong dianggap "tidak ada catatan" (null).
  Future<void> ubahCatatan(Gempa gempa, String catatan) async {
    final isi = catatan.trim();
    await _db.ubahCatatan(gempa.id, isi.isEmpty ? null : isi);
    await muat();
  }
}
