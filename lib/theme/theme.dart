import 'package:flutter/material.dart';

class AppTheme {
  AppTheme._();

  static const Color primaryIndigo = Color(0xFF4F46E5);
  static const Color primarySoftTint = Color(0xFFEEF0FF);
  static const Color headingNavy = Color(0xFF181A3B);
  static const Color bodyText = Color(0xFF1E293B);
  static const Color mutedSlate = Color(0xFF717688);
  static const Color borderLight = Color(0xFFE5E7EB);
  static const Color inputBorder = Color(0xFFD1D5DB);
  static const Color surfaceWhite = Color(0xFFFFFFFF);
  static const Color accentEmerald = Color(0xFF10B981);
  static const Color accentRose = Color(0xFFEF4444);

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryIndigo,
        primary: primaryIndigo,
        surface: surfaceWhite,
        onSurface: headingNavy,
      ),
      scaffoldBackgroundColor: surfaceWhite,
    );
  }
}
