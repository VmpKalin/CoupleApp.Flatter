import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // ─── Brand Colors ───

  static const Color primary = Color(0xFFE91E63);
  static const Color primaryLight = Color(0xFFF48FB1);
  static const Color primaryDark = Color(0xFFC2185B);

  static const Color secondary = Color(0xFF9C27B0);
  static const Color secondaryLight = Color(0xFFCE93D8);
  static const Color secondaryDark = Color(0xFF7B1FA2);

  static const Color accent = Color(0xFFFF6F61);
  static const Color accentLight = Color(0xFFFF8A80);

  // ─── Light Theme Colors ───

  static const Color backgroundLight = Color(0xFFFFF5F7);
  static const Color onBackgroundLight = Color(0xFF2D2D2D);
  static const Color surfaceLight = Colors.white;
  static const Color onSurfaceLight = Color(0xFF2D2D2D);
  static const Color surfaceVariantLight = Color(0xFFF5F0F1);
  static const Color onSurfaceVariantLight = Color(0xFF5C5C5C);

  static const Color textPrimaryLight = Color(0xFF2D2D2D);
  static const Color textSecondaryLight = Color(0xFF757575);
  static const Color textHintLight = Color(0xFFBDBDBD);

  // ─── Dark Theme Colors ───

  static const Color backgroundDark = Color(0xFF1A1A2E);
  static const Color onBackgroundDark = Color(0xFFF5F5F5);
  static const Color surfaceDark = Color(0xFF252540);
  static const Color onSurfaceDark = Color(0xFFF5F5F5);
  static const Color surfaceVariantDark = Color(0xFF2F2F4A);
  static const Color onSurfaceVariantDark = Color(0xFFBDBDBD);

  static const Color textPrimaryDark = Color(0xFFF5F5F5);
  static const Color textSecondaryDark = Color(0xFFBDBDBD);
  static const Color textHintDark = Color(0xFF757575);

  // ─── Semantic Colors ───

  static const Color error = Color(0xFFE53935);
  static const Color errorLight = Color(0xFFEF5350);
  static const Color onError = Colors.white;
  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFFFC107);

  // ─── Neutral ───

  static const Color divider = Color(0xFFEEEEEE);
  static const Color dividerDark = Color(0xFF3A3A5A);

  // ─── Convenience Aliases ───

  static const Color background = backgroundLight;
  static const Color surface = surfaceLight;
  static const Color textPrimary = textPrimaryLight;
  static const Color textSecondary = textSecondaryLight;
  static const Color textHint = textHintLight;
  static const Color onPrimary = Colors.white;
  static const Color onSecondary = Colors.white;
  static const Color cardShadow = Color(0x1A000000);

  // Calendar event preset colors
  static const List<Color> eventColors = [
    Color(0xFFE91E63),
    Color(0xFF9C27B0),
    Color(0xFF2196F3),
    Color(0xFF4CAF50),
    Color(0xFFFF9800),
    Color(0xFF795548),
  ];

  // ─── Gradients ───

  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, secondary],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient softGradient = LinearGradient(
    colors: [Color(0xFFFCE4EC), Color(0xFFF3E5F5)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
