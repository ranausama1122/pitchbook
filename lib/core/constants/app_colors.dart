import 'package:flutter/material.dart';

class AppColors {
  // Primary green cricket theme
  static const Color primary = Color(0xFF1A7F5A);
  static const Color primaryLight = Color(0xFF22A870);
  static const Color primaryDark = Color(0xFF115C40);

  // Accent blue
  static const Color accent = Color(0xFF2563EB);

  // Backgrounds
  static const Color background = Color(0xFFF0F4F0);
  static const Color surface = Color(0xFFFFFFFF);

  // Text colors
  static const Color textPrimary = Color(0xFF0F1F15);
  static const Color textSecondary = Color(0xFF4A6355);
  static const Color textHint = Color(0xFF8AAA97);

  // Status colors
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color danger = Color(0xFFEF4444);

  // Border
  static const Color border = Color(0x1F1A7F5A);

  // Gradient
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0F4C35), Color(0xFF1A7F5A)],
  );

  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1A7F5A), Color(0xFF2563EB)],
  );
}