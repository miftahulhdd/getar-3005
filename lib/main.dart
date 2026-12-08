import 'package:flutter/material.dart';

import 'pages/login_page.dart';

void main() {
  runApp(const GetarApp());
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
