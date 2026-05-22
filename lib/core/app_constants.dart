import 'package:flutter/material.dart';

class AppColors {
  static const primary = Color(0xFF006A4E);
  static const secondary = Color(0xFFD4AF37);
  static const darkBg = Color(0xFF0F172A);
  static const lightBg = Color(0xFFF8FAFC);
  static const cardBg = Colors.white;
  static const textPrimary = Color(0xFF111827);
  static const textSecondary = Color(0xFF6B7280);
}

class AppGradients {
  static const g1 = LinearGradient(colors: [AppColors.primary, AppColors.darkBg]);
  static const g2 = LinearGradient(colors: [AppColors.primary, Color(0xFF0A7F5A)]);
}
