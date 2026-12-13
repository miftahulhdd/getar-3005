// Pilihan sumber daftar gempa dari BMKG.
enum SumberGempa {
  dirasakan('/dirasakan', 'Dirasakan'),
  terkini('/m5', 'M5+');

  const SumberGempa(this.path, this.label);

  final String path; // bagian akhir URL, ditempel setelah alamat dasar BMKG
  final String label; // teks yang tampil di tombol
}
