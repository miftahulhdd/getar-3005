import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'providers/gempa_provider.dart';
import 'services/bmkg_services.dart';
import 'services/pengaturan_services.dart';
import 'providers/tersimpan_provider.dart';
import 'services/database_services.dart';
import 'services/auth_services.dart';
import 'widgets/gerbang_login.dart';

// async: main menunggu Firebase siap dulu sebelum aplikasi tampil.
Future<void> main() async {
  // Wajib dipanggil sebelum memakai plugin (Firebase) sebelum runApp.
  WidgetsFlutterBinding.ensureInitialized();
  // Menyambungkan aplikasi ke proyek Firebase milik kita
  // (data proyeknya ada di firebase_options.dart buatan flutterfire).
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(
    // Provider dipasang di paling atas bair bisa diakses semua halaman.
    MultiProvider(
      providers: [
        // Provider biasa (bukan ChangeNotifier): cukup berbagi satu objek.
        Provider(create: (context) => AuthService()),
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
        fontFamily: 'Plus Jakarta Sans', // font default aplikasi
      ),
      // Gerbang memilih LoginPage atau HomePage sesuai status login.
      home: const GerbangLogin(),
    );
  }
}
