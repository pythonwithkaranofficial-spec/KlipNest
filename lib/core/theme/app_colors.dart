import 'package:flutter/material.dart';

/// KlipNest Design System – Color Tokens
class AppColors {
  AppColors._();

  // Primary Palette
  static const Color primary = Color(0xFF6C5CE7);
  static const Color primaryLight = Color(0xFF8B7EF0);
  static const Color primaryDark = Color(0xFF5038D4);

  // Secondary Palette
  static const Color secondary = Color(0xFF00CEC9);
  static const Color secondaryLight = Color(0xFF33E0DC);
  static const Color secondaryDark = Color(0xFF00A8A4);

  // Accent
  static const Color accent = Color(0xFFFD79A8);
  static const Color accentLight = Color(0xFFFF9DBF);
  static const Color accentDark = Color(0xFFE55A8A);

  // Backgrounds – Dark Mode
  static const Color backgroundDark = Color(0xFF0F0F14);
  static const Color surfaceDark = Color(0xFF1A1A22);
  static const Color surfaceVariantDark = Color(0xFF242430);
  static const Color cardDark = Color(0xFF1E1E2A);

  // Backgrounds – Light Mode
  static const Color backgroundLight = Color(0xFFF5F5FA);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceVariantLight = Color(0xFFEEEEF5);
  static const Color cardLight = Color(0xFFFFFFFF);

  // Text
  static const Color textPrimaryDark = Color(0xFFFFFFFF);
  static const Color textSecondaryDark = Color(0xFFB0B0C0);
  static const Color textTertiaryDark = Color(0xFF6B6B80);

  static const Color textPrimaryLight = Color(0xFF1A1A2E);
  static const Color textSecondaryLight = Color(0xFF5A5A70);
  static const Color textTertiaryLight = Color(0xFF9090A0);

  // Status Colors
  static const Color success = Color(0xFF00E676);
  static const Color warning = Color(0xFFFFD600);
  static const Color error = Color(0xFFFF5252);
  static const Color info = Color(0xFF448AFF);

  // Recording Indicator
  static const Color recording = Color(0xFFFF3B30);

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, secondary],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient accentGradient = LinearGradient(
    colors: [primary, accent],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient darkGradient = LinearGradient(
    colors: [backgroundDark, surfaceDark],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient glowGradient = LinearGradient(
    colors: [
      Color(0xFF6C5CE7),
      Color(0xFF00CEC9),
      Color(0xFFFD79A8),
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Overlay / Glass
  static Color glassWhite = Colors.white.withValues(alpha: 0.08);
  static Color glassBorder = Colors.white.withValues(alpha: 0.12);
  static Color glassOverlay = Colors.black.withValues(alpha: 0.4);
}
