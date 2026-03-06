import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  // Primary palette
  static const Color primaryCyan = Color(0xFF00D4FF);
  static const Color primaryDark = Color(0xFF0095D6);
  static const Color accentPurple = Color(0xFF7C3AED);
  static const Color accentPurpleLight = Color(0xFF9D5FF5);

  // Background
  static const Color background = Color(0xFF0A0E1A);
  static const Color surface = Color(0xFF121826);
  static const Color surfaceVariant = Color(0xFF1A2235);
  static const Color surfaceElevated = Color(0xFF1E2A3E);

  // Text
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFA0AEC0);
  static const Color textHint = Color(0xFF4A5568);

  // Semantic
  static const Color success = Color(0xFF34D399);
  static const Color error = Color(0xFFF56565);
  static const Color warning = Color(0xFFF6E05E);

  // Gradients
  static const LinearGradient cyanPurpleGradient = LinearGradient(
    colors: [primaryCyan, accentPurple],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient cardGradient = LinearGradient(
    colors: [Color(0xFF1A2235), Color(0xFF121826)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient balanceCardGradient = LinearGradient(
    colors: [Color(0xFF0D1929), Color(0xFF0A1440), Color(0xFF120A2E)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    stops: [0.0, 0.5, 1.0],
  );

  // Glow
  static List<BoxShadow> cyanGlow = [
    BoxShadow(
      color: primaryCyan.withOpacity(0.35),
      blurRadius: 20,
      spreadRadius: 2,
    ),
  ];

  static List<BoxShadow> purpleGlow = [
    BoxShadow(
      color: accentPurple.withOpacity(0.35),
      blurRadius: 20,
      spreadRadius: 2,
    ),
  ];

  static List<BoxShadow> cardShadow = [
    BoxShadow(
      color: Colors.black.withOpacity(0.4),
      blurRadius: 24,
      spreadRadius: 0,
      offset: const Offset(0, 8),
    ),
    BoxShadow(
      color: primaryCyan.withOpacity(0.05),
      blurRadius: 40,
      spreadRadius: -8,
      offset: const Offset(0, 4),
    ),
  ];
}

class AppTextStyles {
  static TextStyle display(BuildContext context) =>
      GoogleFonts.inter(fontSize: 40, fontWeight: FontWeight.w800, color: AppColors.textPrimary, letterSpacing: -1.5);

  static TextStyle h1(BuildContext context) =>
      GoogleFonts.inter(fontSize: 28, fontWeight: FontWeight.w700, color: AppColors.textPrimary, letterSpacing: -0.5);

  static TextStyle h2(BuildContext context) =>
      GoogleFonts.inter(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.textPrimary);

  static TextStyle h3(BuildContext context) =>
      GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.textPrimary);

  static TextStyle body(BuildContext context) =>
      GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w400, color: AppColors.textPrimary);

  static TextStyle bodySecondary(BuildContext context) =>
      GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w400, color: AppColors.textSecondary);

  static TextStyle caption(BuildContext context) =>
      GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w400, color: AppColors.textSecondary);

  static TextStyle button(BuildContext context) =>
      GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary, letterSpacing: 0.3);

  static TextStyle amount(BuildContext context) =>
      GoogleFonts.inter(fontSize: 36, fontWeight: FontWeight.w800, color: AppColors.textPrimary, letterSpacing: -1);
}
