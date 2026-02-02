import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFF6C63FF);
  static const Color secondary = Color(0xFF03DAC6);
  static const Color background = Color(0xFF0F0F1E);
  static const Color surface = Color(0xFF1E1E2E);
  static const Color error = Color(0xFFCF6679);
  static const Color textPrimary = Colors.white;
  static const Color textSecondary = Colors.white70;
  
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF6C63FF), Color(0xFF8E84FF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient accentGradient = LinearGradient(
    colors: [Color(0xFFFF00CC), Color(0xFF333399)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
