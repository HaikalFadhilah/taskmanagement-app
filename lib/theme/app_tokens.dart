import 'package:flutter/material.dart';

class AppRadius {
  AppRadius._();
  static const double input = 20;
  static const double card = 24;
  static const double cardLg = 28;
  static const double sheet = 36;
  static const double pill = 999;
}

class AppSpacing {
  AppSpacing._();
  static const double screen = 20;
  static const double section = 24;
  static const double card = 20;
  static const double grid = 14;
  static const double list = 12;
}

class AppShadow {
  AppShadow._();
  static List<BoxShadow> card = [
    BoxShadow(
      color: const Color(0xFF4B45B2).withValues(alpha: 0.06),
      blurRadius: 24,
      offset: const Offset(0, 8),
    ),
  ];
  static List<BoxShadow> soft = [
    BoxShadow(
      color: const Color(0xFF4B45B2).withValues(alpha: 0.12),
      blurRadius: 12,
      offset: const Offset(0, 4),
    ),
  ];
  static List<BoxShadow> fab = [
    BoxShadow(
      color: const Color(0xFF4B45B2).withValues(alpha: 0.35),
      blurRadius: 24,
      offset: const Offset(0, 10),
    ),
  ];
  static List<BoxShadow> nav = [
    BoxShadow(
      color: const Color(0xFF1A1A29).withValues(alpha: 0.05),
      blurRadius: 20,
      offset: const Offset(0, -4),
    ),
  ];
}
