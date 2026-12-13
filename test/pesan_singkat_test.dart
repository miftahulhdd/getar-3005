import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:getar_3005/widgets/snackbar_singkat.dart';

void main() {
  testWidgets('SnackBar hilang sendiri setelah 5 detik', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          // Builder agar context-nya sudah berada di dalam Scaffold.
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => tampilkanPesan(context, 'Gempa disimpan'),
              child: const Text('Simpan'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle(); // tunggu animasi muncul selesai
    expect(find.text('Gempa disimpan'), findsOneWidget);

    // Majukan waktu 4 detik: pesan masih ada.
    await tester.pump(const Duration(seconds: 4));
    expect(find.text('Gempa disimpan'), findsOneWidget);

    // Lewat 5 detik + animasi menghilang: pesan sudah tidak ada.
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('Gempa disimpan'), findsNothing);
  });

  testWidgets('pesan baru langsung menggantikan pesan lama', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => Column(
              children: [
                TextButton(
                  onPressed: () => tampilkanPesan(context, 'Pesan pertama'),
                  child: const Text('Satu'),
                ),
                TextButton(
                  onPressed: () => tampilkanPesan(context, 'Pesan kedua'),
                  child: const Text('Dua'),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Satu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dua'));
    await tester.pumpAndSettle();

    // Pesan kedua tidak antre di belakang pesan pertama.
    expect(find.text('Pesan pertama'), findsNothing);
    expect(find.text('Pesan kedua'), findsOneWidget);
  });
}
