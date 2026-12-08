// Pilihan sumber daftar gempa dari BMKG.
enum SumberGempa {
  dirasakan('gempadirasakan.json', 'Dirasakan'),
  terkini('gempaterkini.json', 'M5+');

  const SumberGempa(this.namaFile, this.label);

  final String namaFile; // nama file JSON di server BMKG
  final String label; // teks yang tampil di tombol
}
