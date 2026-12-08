import 'package:flutter/foundation.dart';

import '../models/gempa.dart';
import '../services/bmkg_services.dart';

// State bersama: daftar gempa + ambang magnitudo. Dipakai di HomePage dan SettingsPage.
class GempaProvider extends ChangeNotifier {
  final BmkgService _service;

  GempaProvider(this._service);

  List<Gempa> _semuaGempa = [];
  bool _isLoading = false;
  String? _pesanError;
  double _ambang = 5.0;

  // Getter. halaman hanya boleh baca, tidak mengubah langsung.
  bool get isLoading => _isLoading;
  String? get pesanError => _pesanError;
  double get ambang => _ambang;
  int get jumlahSemua => _semuaGempa.length;

  // Gempa yang magnitudonya >= ambang.
  List<Gempa> get gempaTersaring =>
      _semuaGempa.where((g) => g.magnitudo >= _ambang).toList();

  Future<void> muatGempa() async {
    _isLoading = true;
    _pesanError = null;
    notifyListeners(); // beri tahu UI. tampilkan loading

    try {
      _semuaGempa = await _service.ambilGempaTerkini();
    } on BmkgException catch (e) {
      _pesanError = e.pesan;
    } finally {
      _isLoading = false;
      notifyListeners(); // beri tahu UI. tampilkan hasil / error
    }
  }

  void ubahAmbang(double nilai) {
    _ambang = nilai;
    notifyListeners();
  }
}
