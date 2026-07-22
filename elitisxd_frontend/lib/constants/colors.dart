import 'package:flutter/material.dart';

/// App color palette — Dark theme inspired by Letterboxd & Netflix.
/// Semua warna tersentralisasi di sini untuk konsistensi desain.
class AppColors {
  AppColors._(); // Prevent instantiation

  // ─── Core Palette ─────────────────────────────────────────
  static const Color primary = Color(0xFF00C853);
  static const Color secondary = Color(0xFF64DD17);
  static const Color accent = Color(0xFFFFC107);

  // ─── Background & Surface ─────────────────────────────────
  static const Color background = Color(0xFF121212);
  static const Color surface = Color(0xFF1E1E1E);
  static const Color surfaceLight = Color(0xFF2A2A2A);
  static const Color surfaceBorder = Color(0xFF333333);

  // ─── Text ─────────────────────────────────────────────────
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFBDBDBD);
  static const Color textMuted = Color(0xFF757575);
  static const Color textHint = Color(0xFF616161);

  // ─── Status ───────────────────────────────────────────────
  static const Color error = Color(0xFFF44336);
  static const Color success = Color(0xFF00C853);
  static const Color warning = Color(0xFFFFC107);
  static const Color info = Color(0xFF2196F3);

  // ─── Misc ─────────────────────────────────────────────────
  static const Color divider = Color(0xFF2C2C2C);
  static const Color shimmerBase = Color(0xFF1E1E1E);
  static const Color shimmerHighlight = Color(0xFF2A2A2A);
  static const Color overlay = Color(0x80000000); // 50% black

  // ─── Rating Stars ─────────────────────────────────────────
  static const Color starFilled = Color(0xFFFFC107);
  static const Color starEmpty = Color(0xFF424242);

  // ─── Radius Constants ─────────────────────────────────────
  static const double cardRadius = 16.0;
  static const double buttonRadius = 14.0;
  static const double inputRadius = 14.0;
  static const double chipRadius = 20.0;
}
