import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../pages/home_page.dart';
import '../pages/login_page.dart';
import '../services/auth_services.dart';

// Mendengarkan authStateChanges.
// Belum login -> LoginPage. Sudah login -> HomePage.
class GerbangLogin extends StatefulWidget {
  const GerbangLogin({super.key});

  @override
  State<GerbangLogin> createState() => _GerbangLoginState();
}

class _GerbangLoginState extends State<GerbangLogin> {
  late final Stream<User?> _perubahanLogin;

  @override
  void initState() {
    super.initState();
    // Stream diambil sekali saja di initState. Kalau diambil di build,
    // setiap build membuat stream baru dan StreamBuilder mulai dari awal lagi.
    _perubahanLogin = context.read<AuthService>().perubahanLogin();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: _perubahanLogin,
      builder: (context, snapshot) {
        // Belum ada kabar dari Firebase (sesaat setelah aplikasi dibuka).
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        // null = belum login.
        if (snapshot.data == null) return const LoginPage();
        return const HomePage();
      },
    );
  }
}
