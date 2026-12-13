import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'pages/login_page.dart';
import 'providers/gempa_provider.dart';
import 'services/bmkg_services.dart';
import 'services/pengaturan_services.dart';
import 'providers/tersimpan_provider.dart';
import 'services/database_services.dart';

void main() {
  runApp(
    // Provider dipasang di paling atas bair bisa diakses semua halaman.
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (context) =>
              GempaProvider(BmkgService(), PengaturanService())..mulai(),
        ),
        ChangeNotifierProvider(
          create: (context) => TersimpanProvider(DatabaseService())..muat(),
        ),
      ],
      child: const GetarApp(),
    ),
  );
}

class GetarApp extends StatelessWidget {
  const GetarApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Getar',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFD84315)),
        useMaterial3: true,
      ),
      home: const LoginPage(),
    );
  }
}
