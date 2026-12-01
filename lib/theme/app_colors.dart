import 'package:flutter/material.dart';

/// FlowTask palette tokens.
///
/// Values are resolved from the active [Brightness] so the light design from
/// the handoff stays exactly as specified while dark mode swaps the same
/// tokens for their night counterparts. Call [use] before building the theme.
class AppColors {
  AppColors._();

  static Brightness _brightness = Brightness.light;

  static Brightness get brightness => _brightness;
  static bool get isDark => _brightness == Brightness.dark;

  static void use(Brightness brightness) => _brightness = brightness;

  static Color _pick(Color light, Color dark) => isDark ? dark : light;

  static Color get primary => _pick(const Color(0xFF4B45B2), const Color(0xFF8B84F5));
  static Color get primaryDark => _pick(const Color(0xFF332B9A), const Color(0xFF5B54C9));
  static Color get primarySoft => _pick(const Color(0xFF6C63E0), const Color(0xFFA9A2FF));
  static Color get background => _pick(const Color(0xFFFCF8FF), const Color(0xFF121019));
  static Color get surface => _pick(const Color(0xFFFFFFFF), const Color(0xFF1C1926));
  static Color get lavender => _pick(const Color(0xFFEFECFF), const Color(0xFF2A2640));
  static Color get lavenderStrong => _pick(const Color(0xFFE3DFFF), const Color(0xFF3A3552));
  static Color get lavenderLow => _pick(const Color(0xFFF5F2FF), const Color(0xFF211E2E));
  static Color get text => _pick(const Color(0xFF1A1A29), const Color(0xFFF2EFFF));
  static Color get textMuted => _pick(const Color(0xFF474553), const Color(0xFFC7C3D6));
  static Color get textSubtle => _pick(const Color(0xFF777584), const Color(0xFF9A96AB));
  static Color get outline => _pick(const Color(0xFFC8C4D5), const Color(0xFF4C4860));
  static Color get success => _pick(const Color(0xFF22C55E), const Color(0xFF4ADE80));
  static Color get danger => _pick(const Color(0xFFBA1A1A), const Color(0xFFFF8A80));
  static Color get dangerSoft => _pick(const Color(0xFFFFDAD6), const Color(0xFF4A2222));
  static Color get warning => _pick(const Color(0xFFF59E0B), const Color(0xFFFBBF24));
  static Color get priorityLow => _pick(const Color(0xFF8981FF), const Color(0xFFB3ADFF));

  static LinearGradient get gradientPrimary => isDark
      ? const LinearGradient(colors: [Color(0xFF5B54D6), Color(0xFF7D75EA)])
      : const LinearGradient(colors: [Color(0xFF4B45B2), Color(0xFF6C63E0)]);

  static LinearGradient get gradientPrimaryVertical => isDark
      ? const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF7D75EA), Color(0xFF5B54D6)],
        )
      : const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF6C63E0), Color(0xFF4B45B2)],
        );
}
