import 'package:flutter/material.dart';

/// Palet warna app_retribusi — terinspirasi myTelkomsel
/// Warna utama: merah Telkomsel (#E5001A) dengan aksen magenta (#FF0055)
class RetribusiColors {
  RetribusiColors._();

  // Primary palette — Telkomsel Red
  static const Color primary = Color(0xFFE5001A);
  static const Color primaryDark = Color(0xFFB0001A);
  static const Color primaryLight = Color(0xFFFF4444);

  // Gradient pair (header/card hero)
  static const Color gradientStart = Color(0xFFE5001A);
  static const Color gradientEnd = Color(0xFFFF0055);

  // Accent — magenta accents
  static const Color accent = Color(0xFFFF0055);

  // Surface & background
  static const Color surface = Color(0xFFF5F6FA);
  static const Color cardBg = Colors.white;
  static const Color divider = Color(0xFFE8EAF0);

  // Text
  static const Color textPrimary = Color(0xFF1A1A2E);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color textOnPrimary = Colors.white;

  // Status tagihan
  static const Color lunas = Color(0xFF16A34A);
  static const Color belumLunas = Color(0xFFE5001A);
  static const Color jatuhTempo = Color(0xFFF59E0B);
  static const Color menunggu = Color(0xFF6366F1);

  // Retribusi category colors
  static const Color categoryPasar = Color(0xFF059669);
  static const Color categoryAset = Color(0xFF2563EB);
  static const Color categorySampah = Color(0xFFD97706);
  static const Color categoryLainnya = Color(0xFF7C3AED);

  // Linear gradient helpers
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [gradientStart, gradientEnd],
  );

  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFE5001A), Color(0xFFAA0033)],
  );

  static const LinearGradient darkRedGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFE5001A), Color(0xFF8B0000)],
  );
}
