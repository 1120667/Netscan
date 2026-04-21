import 'package:flutter/material.dart';

class AppTheme {
  static const Color primaryCyan = Color(0xFF00D4FF);
  static const Color primaryPurple = Color(0xFF7B2FFF);
  static const Color accentGreen = Color(0xFF00FF87);
  static const Color accentYellow = Color(0xFFFFD32A);
  static const Color accentRed = Color(0xFFFF4757);

  static const Color bgDark = Color(0xFF0A0E1A);
  static const Color cardDark = Color(0xFF131929);
  static const Color bgLight = Color(0xFFF8FAFC);
  static const Color cardLight = Color(0xFFFFFFFF);
  static const Color textDark = Color(0xFF1A1A2E);
  static const Color textLight = Color(0xFFFFFFFF);
  static const Color mutedDark = Color(0xFF64748B);
  static const Color mutedLight = Color(0xFF94A3B8);

  static Color bg(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? bgDark : bgLight;

  static Color card(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? cardDark : cardLight;

  static Color text(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? textLight : textDark;

  static Color muted(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? mutedDark : mutedLight;

  static Color primary(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? primaryCyan : primaryCyan;

  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;
}