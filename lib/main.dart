import 'package:flutter/material.dart';
import 'core/theme/apptheme.dart';
import 'shared/navigation/main_wrapper.dart';

void main() {
  // Memastikan binding Flutter sudah siap sebelum render widget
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
      
      // Menerapkan tema warna dan tipografi LeleQu
      theme: AppTheme.lightTheme,
      
      // Mengarahkan tampilan awal ke Bottom Navigation Wrapper
      home: const MainNavigationWrapper(),
    );
  }
}