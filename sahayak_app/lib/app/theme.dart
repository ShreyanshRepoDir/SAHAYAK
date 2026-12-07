import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import 'colors.dart';

/// Serif style for headings (Lora; Devanagari falls back to Noto Serif Devanagari).
TextStyle serif({double size = 26, FontWeight weight = FontWeight.w600, Color color = AppColors.text}) {
  return GoogleFonts.lora(fontSize: size, fontWeight: weight, color: color, height: 1.25).copyWith(
    fontFamilyFallback: [GoogleFonts.notoSerifDevanagari().fontFamily!],
  );
}

/// Sans style for body text (Noto Sans + Noto Sans Devanagari).
TextStyle sans({double size = 20, FontWeight weight = FontWeight.w400, Color color = AppColors.text, double height = 1.45}) {
  return GoogleFonts.notoSans(fontSize: size, fontWeight: weight, color: color, height: height).copyWith(
    fontFamilyFallback: [GoogleFonts.notoSansDevanagari().fontFamily!],
  );
}

ThemeData buildTheme() {
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      primary: AppColors.primary,
      surface: AppColors.background,
      onSurface: AppColors.text,
      error: AppColors.danger,
    ),
    scaffoldBackgroundColor: AppColors.background,
  );
  return base.copyWith(
    textTheme: base.textTheme.apply(
      fontFamily: GoogleFonts.notoSans().fontFamily,
      bodyColor: AppColors.text,
      displayColor: AppColors.text,
      fontFamilyFallback: [GoogleFonts.notoSansDevanagari().fontFamily!],
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.text,
      contentTextStyle: sans(size: 18, color: Colors.white),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: const BorderSide(color: AppColors.borderStrong)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: const BorderSide(color: AppColors.borderStrong)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: const BorderSide(color: AppColors.primary, width: 2)),
      hintStyle: sans(size: 18, color: AppColors.textMuted),
    ),
  );
}
