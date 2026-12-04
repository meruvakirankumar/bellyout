import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const bg = Color(0xFF0A0A0F);
  static const card = Color(0xFF14141F);
  static const cardHover = Color(0xFF1A1A2E);
  static const elevated = Color(0xFF1E1E30);
  static const text = Color(0xFFF0F0F5);
  static const textSecondary = Color(0xFF8888AA);
  static const textMuted = Color(0xFF555570);
  static const accent = Color(0xFFFF6B35);
  static const accentLight = Color(0xFFFF8C5A);
  static const accent2 = Color(0xFFE63946);
  static const accent3 = Color(0xFFF77F00);
  static const green = Color(0xFF2ECC71);
  static const blue = Color(0xFF3498DB);
  static const purple = Color(0xFF9B59B6);
  static const yellow = Color(0xFFF1C40F);
}

ThemeData buildAppTheme() {
  final base = ThemeData.dark(useMaterial3: true);
  return base.copyWith(
    scaffoldBackgroundColor: AppColors.bg,
    colorScheme: const ColorScheme.dark(
      primary: AppColors.accent,
      secondary: AppColors.accent2,
      surface: AppColors.card,
    ),
    textTheme: GoogleFonts.interTextTheme(base.textTheme).apply(
      bodyColor: AppColors.text,
      displayColor: AppColors.text,
    ),
    cardTheme: CardThemeData(
      color: AppColors.card,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.white.withValues(alpha: 0.05)),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: const Color(0xF20E0E16),
      indicatorColor: AppColors.accent.withValues(alpha: 0.18),
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return GoogleFonts.inter(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: selected ? AppColors.accent : AppColors.textMuted,
        );
      }),
    ),
  );
}
