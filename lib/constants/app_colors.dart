import 'package:flutter/material.dart';

/// Single source of truth for every color in the app.
/// Widgets must never write `Color(0x...)` or `Colors.x` directly — they
/// reference this palette so the theme can be changed from one place.
class AppColors {
  AppColors._();

  static const Color primary = Color(0xFF2563EB);
  static const Color primaryDark = Color(0xFF1D4ED8);

  static const Color background = Color(0xFFF8FAFC);
  static const Color surface = Colors.white;

  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF64748B);

  static const Color divider = Color(0xFFE2E8F0);

  static const Color startAction = Color(0xFF16A34A);
  static const Color stopAction = Color(0xFFDC2626);

  static const Color batteryGood = Color(0xFF16A34A);
  static const Color batteryLow = Color(0xFFDC2626);
}
