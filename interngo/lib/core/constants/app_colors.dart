import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Primary Palette
  static const Color primary = Color(0xFF4A00E0);
  static const Color primaryDark = Color(0xFF3700B3);
  static const Color primaryLight = Color(0xFF7C4DFF);
  static const Color secondary = Color(0xFF2979FF);
  static const Color accent = Color(0xFF00C6FF);

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF4A00E0), Color(0xFF8E2DE2)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient secondaryGradient = LinearGradient(
    colors: [Color(0xFF2979FF), Color(0xFF00C6FF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient cardGradient = LinearGradient(
    colors: [Color(0xFF667eea), Color(0xFF764ba2)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Backgrounds
  static const Color background = Color(0xFFF8F6FF);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color cardBg = Color(0xFFFFFFFF);

  // Text
  static const Color textPrimary = Color(0xFF1A1A2E);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color textLight = Color(0xFF9CA3AF);
  static const Color textOnPrimary = Color(0xFFFFFFFF);

  // Status Colors
  static const Color info = Color(0xFF29B6F6);
  static const Color warning = Color(0xFFFFA726);
  static const Color success = Color(0xFF43A047);
  static const Color error = Color(0xFFEF5350);
  static const Color pending = Color(0xFFFFA726);
  static const Color pendingBg = Color(0xFFFFF8E1);
  static const Color reviewed = Color(0xFF29B6F6);
  static const Color reviewedBg = Color(0xFFE1F5FE);
  static const Color accepted = Color(0xFF66BB6A);
  static const Color acceptedBg = Color(0xFFE8F5E9);
  static const Color rejected = Color(0xFFEF5350);
  static const Color rejectedBg = Color(0xFFFFEBEE);
  static const Color shortlisted = Color(0xFFAB47BC);
  static const Color shortlistedBg = Color(0xFFF3E5F5);

  // Neutral
  static const Color divider = Color(0xFFE5E7EB);
  static const Color border = Color(0xFFE0E0E0);
  static const Color shadow = Color(0x1A000000);
  static const Color shimmerBase = Color(0xFFE0E0E0);
  static const Color shimmerHighlight = Color(0xFFF5F5F5);

  // Category Colors
  static const List<Color> categoryColors = [
    Color(0xFF4A00E0),
    Color(0xFF2979FF),
    Color(0xFF00BCD4),
    Color(0xFF43A047),
    Color(0xFFFF7043),
    Color(0xFFAB47BC),
    Color(0xFFEC407A),
    Color(0xFF78909C),
  ];
}
