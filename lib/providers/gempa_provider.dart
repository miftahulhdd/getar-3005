import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/gempa.dart';
import '../models/sumber_gempa.dart';
import '../services/bmkg_services.dart';

// State bersama: daftar gempa, ambang magnitudo, dan gempa terbaru.
// Dipakai di HomePage dan SettingsPage.
class GempaProvider extends ChangeNotifier {
  final BmkgService _service;

  GempaProvider(this._service);

  // ---- Daftar gempa ----
  List<Gempa> _semuaGempa = [];
  bool _isLoading = false;
  String? _pesanError;
  double? _ambang; // null = tidak ada filter (defaultnya)
  SumberGempa _sumber = SumberGempa.dirasakan;

  // ---- Gempa terbaru (autogempa.json) ----
  Gempa? _gempaTerbaru;
  bool _adaGempaBaru = false;
  Timer? _timer;

  // Getter. halaman hanya boleh baca, tidak mengubah langsung.
  bool get isLoading => _isLoading;
  String? get pesanError => _pesanError;
  double? get ambang => _ambang;
  SumberGempa get sumber => _sumber;
  int get jumlahSemua => _semuaGempa.length;
  Gempa? get gempaTerbaru => _gempaTerbaru;
  bool get adaGempaBaru => _adaGempaBaru;

  // Gempa yang magnitudonya >= ambang. Kalau tidak ada filter, kembalikan semua.
  List<Gempa> get gempaTersaring {
    final batas = _ambang;
    if (batas == null) return _semuaGempa;
    return _semuaGempa.where((g) => g.magnitudo >= batas).toList();
  }

  // Dipanggil sekali saat aplikasi dibuka.
  void mulai() {
    muatGempa();
    cekGempaTerbaru();
    // Cek autogempa.json setiap 60 detik (sesuai cache BMKG: max-age=60).
    _timer = Timer.periodic(
      const Duration(seconds: 60),
      (_) => cekGempaTerbaru(),
    );
  }

  Future<void> muatGempa() async {
    _isLoading = true;
    _pesanError = null;
    notifyListeners(); // beri tahu UI. tampilkan loading

    try {
      _semuaGempa = await _service.ambilDaftarGempa(_sumber);
    } on BmkgException catch (e) {
      _pesanError = e.pesan;
    } finally {
      _isLoading = false;
      notifyListeners(); // beri tahu UI. tampilkan hasil / error
    }
  }

  Future<void> cekGempaTerbaru() async {
    try {
      final baru = await _service.ambilGempaTerbaru();
      final lama = _gempaTerbaru;
      _gempaTerbaru = baru;

      // Gempa baru = waktunya beda dengan yang terakhir kita simpan.
      // (lama == null artinya ini pengecekan pertama, jadi bukan "baru")
      final terdeteksiBaru = lama != null && baru.waktu != lama.waktu;
      if (terdeteksiBaru) _adaGempaBaru = true;
      notifyListeners();

      if (terdeteksiBaru) await muatGempa(); // perbarui daftar juga
    } on BmkgException {
      // Sengaja diam: daftar gempa sudah punya tampilan error sendiri,
      // dan pengecekan akan dicoba lagi 60 detik kemudian.
    }
  }

  // Untuk pull-to-refresh: muat daftar dan gempa terbaru bersamaan.
  Future<void> muatUlang() async {
    await Future.wait([muatGempa(), cekGempaTerbaru()]);
  }

  void ubahSumber(SumberGempa sumberBaru) {
    if (sumberBaru == _sumber) return;
    _sumber = sumberBaru;
    _semuaGempa = []; // kosongkan dulu agar tampil loading
    muatGempa();
  }

  void ubahAmbang(double? nilai) {
    // null = matikan filter.
    _ambang = nilai;
    notifyListeners();
  }

  void tutupInfoGempaBaru() {
    _adaGempaBaru = false;
    notifyListeners();
  }

  // Dipanggil otomatis saat provider dibuang. Timer dihentikan.
  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
