import 'package:flutter/material.dart';
import 'core/theme/apptheme.dart';
import 'features/auth/login_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const LeleQuApp());
}

class LeleQuApp extends StatelessWidget {
  const LeleQuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LeleQu',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const LoginPage(),
    );
  }
}