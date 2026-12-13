import 'package:shared_preferences/shared_preferences.dart';

import '../models/sumber_gempa.dart';

// Menyimpan pengaturan kecil (key-value) dengan shared_preferences.
// Data ini tetap ada walaupun aplikasi ditutup.
class PengaturanService {
  // Nama-nama key. Dibuat konstanta supaya tidak salah ketik.
  static const kunciAmbang = 'ambang_magnitudo';
  static const kunciSumber = 'sumber_gempa';
  static const kunciGempaTerakhir = 'id_gempa_terakhir';

  // ---- Filter magnitudo ----
  Future<double?> ambilAmbang() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getDouble(kunciAmbang); // null kalau belum pernah disimpan
  }

  Future<void> simpanAmbang(double? nilai) async {
    final prefs = await SharedPreferences.getInstance();
    if (nilai == null) {
      await prefs.remove(kunciAmbang); // tanpa filter = key dihapus
    } else {
      await prefs.setDouble(kunciAmbang, nilai);
    }
  }

  // ---- Tab terakhir (Dirasakan / M5+) ----
  Future<SumberGempa> ambilSumber() async {
    final prefs = await SharedPreferences.getInstance();
    final nama = prefs.getString(kunciSumber);
    // Cari enum yang namanya cocok. Kalau tidak ada, pakai Dirasakan.
    return SumberGempa.values.firstWhere(
      (s) => s.name == nama,
      orElse: () => SumberGempa.dirasakan,
    );
  }

  Future<void> simpanSumber(SumberGempa sumber) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(kunciSumber, sumber.name);
  }

  // ---- Gempa terbaru yang terakhir dilihat ----
  Future<String?> ambilIdGempaTerakhir() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(kunciGempaTerakhir);
  }

  Future<void> simpanIdGempaTerakhir(String id) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(kunciGempaTerakhir, id);
  }
}
