import 'package:flutter/material.dart';

// Menampilkan SnackBar yang otomatis hilang setelah 5 detik.
// Dipakai di semua halaman supaya perilakunya sama.
void tampilkanPesan(BuildContext context, String pesan) {
  final messenger = ScaffoldMessenger.of(context);

  // Tutup pesan yang masih tampil, supaya pesan baru tidak antre di belakangnya.
  messenger.hideCurrentSnackBar();

  messenger.showSnackBar(
    SnackBar(content: Text(pesan), duration: const Duration(seconds: 5)),
  );
}
