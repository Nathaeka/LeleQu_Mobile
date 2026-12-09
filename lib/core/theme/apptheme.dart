import 'package:flutter/material.dart';

class AppTheme {

  static const Color primaryDark = Color(0xFF0F3E2E);    
  static const Color primaryLight = Color(0xFFA7F3D0);   
  static const Color bgLight = Color(0xFFF3FBF6);        
  static const Color surfaceWhite = Color(0xFFFFFFFF);    
  static const Color orangeSoft = Color(0xFFFFEAD9);     
  static const Color orangeText = Color(0xFFD97706);
  static const Color statusDiproses = Color(0xFFDCFCE7); 
  static const Color textDark = Color(0xFF1E293B);
  static const Color textMuted = Color(0xFF64748B);

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: bgLight,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryDark,
        primary: primaryDark,
        surface: surfaceWhite,
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: surfaceWhite,
        selectedItemColor: primaryDark,
        unselectedItemColor: textMuted,
        type: BottomNavigationBarType.fixed,
        selectedLabelStyle: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
        unselectedLabelStyle: TextStyle(fontSize: 11),
      ),
    );
  }
}