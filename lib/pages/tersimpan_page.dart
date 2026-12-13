import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/gempa_tersimpan.dart';
import '../providers/tersimpan_provider.dart';
import '../widgets/gempa_tile.dart';
import 'detail_page.dart';

class TersimpanPage extends StatelessWidget {
  const TersimpanPage({super.key});

  // Membuka dialog catatan, lalu menyimpan hasilnya ke SQLite.
  Future<void> _ubahCatatan(BuildContext context, GempaTersimpan item) async {
    // showDialog menunggu sampai dialog ditutup, lalu mengembalikan
    // teks catatan (atau null kalau pengguna menekan Batal).
    final hasil = await showDialog<String>(
      context: context,
      builder: (context) => _DialogCatatan(catatanAwal: item.catatan),
    );
    if (hasil == null || !context.mounted) return;

    await context.read<TersimpanProvider>().ubahCatatan(item.gempa, hasil);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TersimpanProvider>();
    final daftar = provider.daftar;

    return Scaffold(
      appBar: AppBar(title: const Text('Gempa Tersimpan')),
      body: _isi(context, provider, daftar),
    );
  }

  Widget _isi(
    BuildContext context,
    TersimpanProvider provider,
    List<GempaTersimpan> daftar,
  ) {
    // 1. Loading
    if (provider.isLoading && daftar.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    // 2. Kosong
    if (daftar.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Text(
            'Belum ada gempa tersimpan.\n'
            'Tekan ikon bookmark di halaman detail gempa untuk menyimpan.',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    // 3. Data
    return ListView.builder(
      itemCount: daftar.length,
      itemBuilder: (context, index) {
        final item = daftar[index];
        final gempa = item.gempa;

        // Dismissible = item bisa digeser (swipe) untuk dihapus.
        return Dismissible(
          key: ValueKey(gempa.id), // wajib unik untuk tiap item
          direction: DismissDirection.endToStart, // geser ke kiri
          background: Container(
            color: Colors.red,
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 24),
            child: const Icon(Icons.delete, color: Colors.white),
          ),
          onDismissed: (_) {
            context.read<TersimpanProvider>().hapus(gempa);
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text('${gempa.wilayah} dihapus')));
          },
          child: Card(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: warnaMagnitudo(gempa.magnitudo),
                foregroundColor: Colors.white,
                child: Text(gempa.magnitudo.toStringAsFixed(1)),
              ),
              title: Text(gempa.wilayah),
              subtitle: Text(
                '${gempa.tanggal} • ${gempa.jam}\n'
                '${item.catatan ?? 'Belum ada catatan'}',
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              isThreeLine: true,
              trailing: IconButton(
                icon: const Icon(Icons.edit_note),
                tooltip: 'Tulis catatan',
                onPressed: () => _ubahCatatan(context, item),
              ),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => DetailPage(gempa: gempa),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}

// Dialog berisi kotak teks untuk menulis catatan.
// StatefulWidget karena punya TextEditingController yang harus di-dispose.
class _DialogCatatan extends StatefulWidget {
  final String? catatanAwal;

  const _DialogCatatan({this.catatanAwal});

  @override
  State<_DialogCatatan> createState() => _DialogCatatanState();
}

class _DialogCatatanState extends State<_DialogCatatan> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    // Isi awal = catatan lama (kalau ada), supaya bisa diedit.
    _controller = TextEditingController(text: widget.catatanAwal);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Catatan'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        maxLines: 4,
        maxLength: 200,
        decoration: const InputDecoration(
          hintText: 'Misal: terasa di kos, lemari bergoyang',
          border: OutlineInputBorder(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context), // tutup tanpa hasil (null)
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _controller.text),
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}
