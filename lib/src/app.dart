import 'package:flutter/material.dart';
import 'pages/login_page.dart';
import 'pages/admin_home.dart';

class AdminApp extends StatelessWidget {
  const AdminApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Parking Admin',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      routes: {
        '/': (_) => const LoginPage(),
        '/home': (_) => const AdminHomePage(),
      },
    );
  }
}
