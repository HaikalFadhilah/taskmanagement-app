import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const primary = Color(0xFF4B45B2);
  static const primaryDark = Color(0xFF332B9A);
  static const primarySoft = Color(0xFF6C63E0);
  static const background = Color(0xFFFCF8FF);
  static const surface = Color(0xFFFFFFFF);
  static const lavender = Color(0xFFEFECFF);
  static const lavenderStrong = Color(0xFFE3DFFF);
  static const lavenderLow = Color(0xFFF5F2FF);
  static const text = Color(0xFF1A1A29);
  static const textMuted = Color(0xFF474553);
  static const textSubtle = Color(0xFF777584);
  static const outline = Color(0xFFC8C4D5);
  static const success = Color(0xFF22C55E);
  static const danger = Color(0xFFBA1A1A);
  static const dangerSoft = Color(0xFFFFDAD6);
  static const warning = Color(0xFFF59E0B);
  static const priorityLow = Color(0xFF8981FF);

  static const gradientPrimary = LinearGradient(
    colors: [primary, primarySoft],
  );
  static const gradientPrimaryVertical = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [primarySoft, primary],
  );
}
