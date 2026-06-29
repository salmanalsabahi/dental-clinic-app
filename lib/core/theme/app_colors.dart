import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Primary (Remains constant)
  static const Color primary = Color(0xFF0A6E7C);
  static const Color primaryLight = Color(0xFF0D8FA0);
  static const Color primaryDark = Color(0xFF064F5A);

  // Background & Surface
  static Color background = const Color(0xFFF8FFFE);
  static Color cardWhite = const Color(0xFFFFFFFF);
  static Color surfaceGray = const Color(0xFFF1F5F9);

  // Gold
  static const Color gold = Color(0xFFC9A84C);
  static const Color goldLight = Color(0xFFE8D5A3);

  // Text
  static Color textPrimary = const Color(0xFF1A1A2E);
  static Color textSecondary = const Color(0xFF6B7280);
  static Color textHint = const Color(0xFF9CA3AF);

  // Status
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);

  // Action Colors
  static Color actionTeal = const Color(0xFFE0F7FA);
  static Color actionPurple = const Color(0xFFEDE7F6);
  static Color actionAmber = const Color(0xFFFFF8E1);
  static Color actionGreen = const Color(0xFFE8F5E9);

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF0A6E7C), Color(0xFF064F59)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient goldGradient = LinearGradient(
    colors: [Color(0xFFC9A84C), Color(0xFFE8D5A3)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static void setDarkMode(bool isDark) {
    if (isDark) {
      background = const Color(0xFF121212);
      cardWhite = const Color(0xFF1E1E1E);
      surfaceGray = const Color(0xFF2C2C2C);
      textPrimary = const Color(0xFFEAEAEA);
      textSecondary = const Color(0xFFA0A0A0);
      textHint = const Color(0xFF707070);
      
      actionTeal = const Color(0xFF003333);
      actionPurple = const Color(0xFF332244);
      actionAmber = const Color(0xFF443311);
      actionGreen = const Color(0xFF113311);
    } else {
      background = const Color(0xFFF8FFFE);
      cardWhite = const Color(0xFFFFFFFF);
      surfaceGray = const Color(0xFFF1F5F9);
      textPrimary = const Color(0xFF1A1A2E);
      textSecondary = const Color(0xFF6B7280);
      textHint = const Color(0xFF9CA3AF);

      actionTeal = const Color(0xFFE0F7FA);
      actionPurple = const Color(0xFFEDE7F6);
      actionAmber = const Color(0xFFFFF8E1);
      actionGreen = const Color(0xFFE8F5E9);
    }
  }
}
