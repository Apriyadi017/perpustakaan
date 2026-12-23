import 'package:flutter/material.dart';

/// Warna bertema perpustakaan: kayu, kertas krem, emas.
class AppColors {
  static const cream = Color(0xFFFBF6EC); // latar halaman
  static const paper = Color(0xFFFFFDF8); // kartu, dialog
  static const sand = Color(0xFFE6DCC8); // garis tipis
  static const parchment = Color(0xFFEBD9B0); // penanda terpilih
  static const wood = Color(0xFF5B3A29); // warna utama
  static const woodDark = Color(0xFF3B2A20);
  static const gold = Color(0xFFC8963E);
  static const forest = Color(0xFF2F5D50);
}

class AppTheme {
  static const serif = 'serif'; // font serif bawaan Android

  static ThemeData get light {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.wood,
      brightness: Brightness.light,
    ).copyWith(
      primary: AppColors.wood,
      onPrimary: AppColors.cream,
      secondary: AppColors.gold,
      primaryContainer: AppColors.parchment,
      onPrimaryContainer: AppColors.woodDark,
      surface: AppColors.cream,
    );

    final base = ThemeData(useMaterial3: true, colorScheme: scheme);
    final tt = base.textTheme;
    TextStyle? serifStyle(TextStyle? s) =>
        s?.copyWith(fontFamily: AppTheme.serif, fontWeight: FontWeight.w700);

    final radius12 = BorderRadius.circular(12);
    OutlineInputBorder border(Color c, [double w = 1]) => OutlineInputBorder(
          borderRadius: radius12,
          borderSide: BorderSide(color: c, width: w),
        );

    return base.copyWith(
      scaffoldBackgroundColor: AppColors.cream,
      textTheme: tt.copyWith(
        headlineLarge: serifStyle(tt.headlineLarge),
        headlineMedium: serifStyle(tt.headlineMedium),
        headlineSmall: serifStyle(tt.headlineSmall),
        titleLarge: serifStyle(tt.titleLarge),
        titleMedium: tt.titleMedium?.copyWith(fontWeight: FontWeight.w600),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.cream,
        foregroundColor: AppColors.wood,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: AppTheme.serif,
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: AppColors.wood,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.paper,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: AppColors.sand),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.paper,
        border: border(AppColors.sand),
        enabledBorder: border(AppColors.sand),
        focusedBorder: border(AppColors.wood, 2),
        errorBorder: border(Colors.red.shade700),
        focusedErrorBorder: border(Colors.red.shade700, 2),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.wood,
          foregroundColor: AppColors.cream,
          shape: RoundedRectangleBorder(borderRadius: radius12),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.wood,
          side: const BorderSide(color: AppColors.wood),
          shape: RoundedRectangleBorder(borderRadius: radius12),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: AppColors.wood,
        foregroundColor: AppColors.cream,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      chipTheme: const ChipThemeData(
        backgroundColor: AppColors.paper,
        selectedColor: AppColors.parchment,
        side: BorderSide(color: AppColors.sand),
        checkmarkColor: AppColors.wood,
      ),
      navigationBarTheme: const NavigationBarThemeData(
        backgroundColor: AppColors.paper,
        surfaceTintColor: Colors.transparent,
        indicatorColor: AppColors.parchment,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.paper,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.woodDark,
        contentTextStyle: const TextStyle(color: AppColors.cream),
        shape: RoundedRectangleBorder(borderRadius: radius12),
      ),
      dividerTheme: const DividerThemeData(color: AppColors.sand, space: 1),
    );
  }
}
