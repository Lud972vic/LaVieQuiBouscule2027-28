import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

/// Design system « La vie qui bouscule » — reprise des tokens de la vitrine
/// (landing/src/styles/global.css) : ivoire, vert profond, terracotta.
class AppColors {
  AppColors._();

  static const ivory = Color(0xFFF7F4EE);
  static const ivoryStrong = Color(0xFFFFFDF9);
  static const green = Color(0xFF263F39);
  static const greenDeep = Color(0xFF1B302B);
  static const terracotta = Color(0xFFC47D62);
  static const terracottaSoft = Color(0xFFE3B7A4);
  static const terracottaInk = Color(0xFF8B422A);
  static const sage = Color(0xFFDCE5D9);
  static const sand = Color(0xFFE7DED1);
  static const charcoal = Color(0xFF252B29);
  static const muted = Color(0xFF55605B);
}

class AppTheme {
  AppTheme._();

  static ThemeData light() {
    final textTheme = GoogleFonts.interTextTheme().apply(
      bodyColor: AppColors.charcoal,
      displayColor: AppColors.green,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.green,
        primary: AppColors.green,
        secondary: AppColors.terracotta,
        surface: AppColors.ivory,
        onSurface: AppColors.charcoal,
      ),
      scaffoldBackgroundColor: AppColors.ivory,
      textTheme: textTheme.copyWith(
        headlineLarge: GoogleFonts.fraunces(
          fontSize: 34,
          fontWeight: FontWeight.w600,
          color: AppColors.green,
          height: 1.15,
        ),
        headlineMedium: GoogleFonts.fraunces(
          fontSize: 26,
          fontWeight: FontWeight.w600,
          color: AppColors.green,
          height: 1.2,
        ),
        titleLarge: GoogleFonts.fraunces(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: AppColors.green,
        ),
        bodyLarge: textTheme.bodyLarge?.copyWith(fontSize: 17, height: 1.55),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.ivory,
        foregroundColor: AppColors.green,
        elevation: 0,
        centerTitle: false,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.ivoryStrong,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: AppColors.green.withValues(alpha: 0.14),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: AppColors.green.withValues(alpha: 0.14),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.terracotta, width: 1.5),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.green,
          foregroundColor: AppColors.ivoryStrong,
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.green,
          minimumSize: const Size.fromHeight(52),
          side: BorderSide(color: AppColors.green.withValues(alpha: 0.3)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.greenDeep,
        contentTextStyle: GoogleFonts.inter(
          color: AppColors.ivoryStrong,
          fontSize: 14,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
