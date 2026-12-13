import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/gempa.dart';
import '../models/sumber_gempa.dart';

// Error dengan pesan yang bisa langsung ditampilkan ke pengguna.
class BmkgException implements Exception {
  final String pesan;

  BmkgException(this.pesan);

  @override
  String toString() => pesan;
}

// Semua urusan HTTP ke BMKG di sini, pisah dari widget.
class BmkgService {
  // Alamat baru BMKG (alamat lama data.bmkg.go.id/DataMKG/TEWS sudah
  // dialihkan/redirect ke sini).
  static const _baseUrl = 'https://www.bmkg.go.id/publik/gempa';

  final http.Client _client;

  // client boleh dikirim dari luar (dipakai saat test dengan MockClient).
  // Kalau tidak dikirim, pakai http.Client() biasa.
  BmkgService({http.Client? client}) : _client = client ?? http.Client();

  // GET daftar 15 gempa (dirasakan atau M5+).
  Future<List<Gempa>> ambilDaftarGempa(SumberGempa sumber) async {
    final data = await _ambilJson(sumber.path);
    final daftarJson = data['Infogempa']['gempa'] as List<dynamic>;

    return daftarJson
        .map((json) => Gempa.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  // GET satu gempa paling baru (dulu: autogempa.json).
  // Bedanya di sini "gempa" berupa satu object, bukan list.
  Future<Gempa> ambilGempaTerbaru() async {
    final data = await _ambilJson(''); // alamat dasar = gempa terbaru
    return Gempa.fromJson(data['Infogempa']['gempa'] as Map<String, dynamic>);
  }

  // Bagian yang sama untuk semua endpoint: get, timeout, cek statusCode, decode json.
  Future<Map<String, dynamic>> _ambilJson(String path) async {
    final uri = Uri.parse('$_baseUrl$path');

    try {
      final response = await _client
          .get(uri)
          .timeout(const Duration(seconds: 10));

      if (response.statusCode != 200) {
        throw BmkgException(
          'Server BMKG lagi bermasalah (kode ${response.statusCode}).',
        );
      }

      return jsonDecode(response.body) as Map<String, dynamic>;
    } on TimeoutException {
      throw BmkgException('Koneksi lama banget. Periksa internet.');
    } on SocketException {
      throw BmkgException('Ga ada koneksi internet.');
    } on http.ClientException {
      throw BmkgException('Gagal terhubung ke server BMKG.');
    } on FormatException {
      throw BmkgException('Data dari BMKG gabisa dibaca.');
    }
  }
}
