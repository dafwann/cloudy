import 'package:flutter/material.dart';

/// Nama keluarga font yang dibundel di assets/fonts/.
class AppFonts {
  AppFonts._();

  static const String body = 'PlusJakartaSans';
  static const String display = 'Poppins';
  static const String number = 'BarlowCondensed';
}

/// Palet warna utama Cloudy dan warna kategori US AQI.
class AppColors {
  AppColors._();

  // Palet utama biru-putih
  static const Color sky = Color(0xFFE6F4FF);
  static const Color light = Color(0xFFA9D4FB);
  static const Color blue = Color(0xFF3B9CFF);
  static const Color primary = Color(0xFF1F6FD1);
  static const Color deep = Color(0xFF0B2F6B);
  static const Color ink = Color(0xFF0B2447);
  static const Color muted = Color(0xFF5F7EA3);
  static const Color line = Color(0xFFDBE9F8);
  static const Color soft = Color(0xFFEEF6FF);
  static const Color white = Color(0xFFFFFFFF);

  // 6 warna kategori US AQI
  static const Color aqiGood = Color(0xFF2FA84F);
  static const Color aqiModerate = Color(0xFFE3B100);
  static const Color aqiSensitive = Color(0xFFF28C1B);
  static const Color aqiUnhealthy = Color(0xFFE5483B);
  static const Color aqiVeryUnhealthy = Color(0xFF8E44AD);
  static const Color aqiHazardous = Color(0xFF7A1F2B);
}

/// Tema Material 3 untuk aplikasi Cloudy dengan kombinasi Poppins & Plus Jakarta Sans.
class AppTheme {
  AppTheme._();

  static ThemeData get light {
    final base = ThemeData(
      useMaterial3: true,
      fontFamily: AppFonts.body,
      colorSchemeSeed: AppColors.primary,
      scaffoldBackgroundColor: AppColors.white,
    );

    return base.copyWith(
      textTheme: base.textTheme.copyWith(
        displayLarge: const TextStyle(
          fontFamily: AppFonts.display,
          fontWeight: FontWeight.w800,
          letterSpacing: -1.0,
          color: AppColors.ink,
        ),
        displayMedium: const TextStyle(
          fontFamily: AppFonts.display,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.5,
          color: AppColors.ink,
        ),
        displaySmall: const TextStyle(
          fontFamily: AppFonts.display,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
          color: AppColors.ink,
        ),
        headlineLarge: const TextStyle(
          fontFamily: AppFonts.display,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
          color: AppColors.ink,
        ),
        headlineMedium: const TextStyle(
          fontFamily: AppFonts.display,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.2,
          color: AppColors.ink,
        ),
        headlineSmall: const TextStyle(
          fontFamily: AppFonts.display,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.1,
          color: AppColors.ink,
        ),
        titleLarge: const TextStyle(
          fontFamily: AppFonts.display,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.0,
          color: AppColors.ink,
        ),
        titleMedium: const TextStyle(
          fontFamily: AppFonts.body,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.1,
          color: AppColors.ink,
        ),
        titleSmall: const TextStyle(
          fontFamily: AppFonts.body,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.1,
          color: AppColors.ink,
        ),
        bodyLarge: const TextStyle(
          fontFamily: AppFonts.body,
          fontWeight: FontWeight.w400,
          letterSpacing: 0.1,
          color: AppColors.ink,
        ),
        bodyMedium: const TextStyle(
          fontFamily: AppFonts.body,
          fontWeight: FontWeight.w400,
          letterSpacing: 0.1,
          color: AppColors.ink,
        ),
        bodySmall: const TextStyle(
          fontFamily: AppFonts.body,
          fontWeight: FontWeight.w400,
          letterSpacing: 0.15,
          color: AppColors.muted,
        ),
      ),
    );
  }
}
