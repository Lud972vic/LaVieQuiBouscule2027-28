import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

/// Design system « La vie qui bouscule » — tokens de la vitrine
/// (landing/src/styles/global.css) : ivoire, vert profond, terracotta.
/// Thème basé sur FlexColorScheme (flexcolor.com) pour les sous-thèmes
/// de composants, avec la palette de marque par-dessus.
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

  static const _subThemes = FlexSubThemesData(
    inputDecoratorIsFilled: true,
    alignedDropdown: true,
    tooltipRadius: 4,
    tooltipSchemeColor: SchemeColor.inverseSurface,
    tooltipOpacity: 0.9,
    snackBarElevation: 6,
    snackBarBackgroundSchemeColor: SchemeColor.inverseSurface,
    navigationRailUseIndicator: true,
  );

  static const _keyColors = FlexKeyColors(
    useSecondary: true,
    useTertiary: true,
    useError: true,
  );

  static ThemeData light() {
    final base = FlexThemeData.light(
      scheme: FlexScheme.jungle,
      subThemesData: _subThemes,
      keyColors: _keyColors,
      visualDensity: FlexColorScheme.comfortablePlatformDensity,
      cupertinoOverrideTheme: const CupertinoThemeData(applyThemeToAll: true),
    );

    final textTheme = GoogleFonts.interTextTheme().apply(
      bodyColor: AppColors.charcoal,
      displayColor: AppColors.green,
    );

    return base.copyWith(
      colorScheme: base.colorScheme.copyWith(
        primary: AppColors.green,
        onPrimary: AppColors.ivoryStrong,
        primaryContainer: AppColors.sage,
        onPrimaryContainer: AppColors.greenDeep,
        secondary: AppColors.terracotta,
        onSecondary: AppColors.ivoryStrong,
        secondaryContainer: AppColors.terracottaSoft,
        onSecondaryContainer: AppColors.terracottaInk,
        surface: AppColors.ivory,
        onSurface: AppColors.charcoal,
        surfaceContainerHighest: AppColors.sand,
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
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 16,
        ),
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

  static ThemeData dark() {
    final base = FlexThemeData.dark(
      scheme: FlexScheme.jungle,
      subThemesData: _subThemes.copyWith(blendOnColors: true),
      keyColors: _keyColors,
      visualDensity: FlexColorScheme.comfortablePlatformDensity,
      cupertinoOverrideTheme: const CupertinoThemeData(applyThemeToAll: true),
    );

    return base.copyWith(
      colorScheme: base.colorScheme.copyWith(
        primary: AppColors.sage,
        onPrimary: AppColors.greenDeep,
        secondary: AppColors.terracottaSoft,
        onSecondary: AppColors.terracottaInk,
      ),
      scaffoldBackgroundColor: AppColors.greenDeep,
    );
  }
}
