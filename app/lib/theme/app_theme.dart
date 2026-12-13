/// Fichier de thème de l'application « La vie qui bouscule ».
///
/// Contient deux classes :
/// - [AppColors] : la palette de couleurs de la marque (ivoire, vert profond,
///   terracotta). Utiliser ces constantes plutôt que des `Color(...)` en dur
///   dans les écrans, pour garder un rendu cohérent.
/// - [AppTheme] : fabrique les thèmes clair et sombre (`light()` et `dark()`),
///   utilisés dans main.dart via `MaterialApp.router(theme: ..., darkTheme: ...)`.
///
/// Comment ça marche : le projet s'appuie sur le package `flex_color_scheme`
/// pour générer une base de thème, puis `_decorate` écrase les styles de
/// chaque composant Material (boutons, cartes, champs de texte...) pour
/// correspondre à l'identité visuelle.
///
/// ⚠️ Partie sensible : les couleurs sont en dur ici. Si tu changes la marque,
/// il faut modifier [AppColors] ET vérifier le contraste des paires
/// `primary`/`onPrimary`, `secondary`/`onSecondary` (lisibilité).
library;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import '../ui/app_page_transitions.dart';

/// Design system « La vie qui bouscule » — ivoire, vert profond, terracotta.
/// Thème basé sur FlexColorScheme pour les sous-thèmes de composants,
/// avec la palette et la typographie de la marque par-dessus.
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
    tooltipRadius: 6,
    tooltipSchemeColor: SchemeColor.inverseSurface,
    tooltipOpacity: 0.92,
    snackBarElevation: 8,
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

    final scheme = base.colorScheme.copyWith(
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
      onSurfaceVariant: AppColors.muted,
      surfaceContainerLowest: AppColors.ivoryStrong,
      surfaceContainerLow: const Color(0xFFF3F0E9),
      surfaceContainer: const Color(0xFFEFEAE1),
      surfaceContainerHigh: AppColors.sand,
      surfaceContainerHighest: const Color(0xFFDFD5C5),
      outline: const Color(0xFF7F8A85),
      outlineVariant: AppColors.sand,
      surfaceTint: Colors.transparent,
      error: const Color(0xFFB3261E),
      onError: Colors.white,
    );

    final textTheme = _textTheme(base.textTheme, Brightness.light);

    return _decorate(
      base,
      scheme: scheme,
      textTheme: textTheme,
      brightness: Brightness.light,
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

    final scheme = base.colorScheme.copyWith(
      primary: AppColors.sage,
      onPrimary: AppColors.greenDeep,
      primaryContainer: const Color(0xFF33554B),
      onPrimaryContainer: AppColors.ivoryStrong,
      secondary: AppColors.terracottaSoft,
      onSecondary: AppColors.terracottaInk,
      secondaryContainer: const Color(0xFF5E3B2C),
      onSecondaryContainer: const Color(0xFFF6D9CC),
      surface: AppColors.greenDeep,
      onSurface: AppColors.ivory,
      onSurfaceVariant: const Color(0xFFB9C6C0),
      surfaceContainerLowest: const Color(0xFF14241F),
      surfaceContainerLow: AppColors.greenDeep,
      surfaceContainer: const Color(0xFF213832),
      surfaceContainerHigh: const Color(0xFF29443D),
      surfaceContainerHighest: const Color(0xFF33534A),
      outline: const Color(0xFF7E938B),
      outlineVariant: const Color(0xFF3B554D),
      surfaceTint: Colors.transparent,
    );

    final textTheme = _textTheme(base.textTheme, Brightness.dark);

    return _decorate(
      base,
      scheme: scheme,
      textTheme: textTheme,
      brightness: Brightness.dark,
    );
  }

  static ThemeData _decorate(
    ThemeData base, {
    required ColorScheme scheme,
    required TextTheme textTheme,
    required Brightness brightness,
  }) {
    final isDark = brightness == Brightness.dark;
    final snackBackground = isDark ? AppColors.ivoryStrong : AppColors.greenDeep;
    final snackForeground = isDark ? AppColors.charcoal : AppColors.ivoryStrong;

    return base.copyWith(
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      canvasColor: scheme.surface,
      cardColor: scheme.surfaceContainerLowest,
      textTheme: textTheme,
      primaryTextTheme: textTheme,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: AppPageTransitionsBuilder(),
          TargetPlatform.iOS: AppPageTransitionsBuilder(),
          TargetPlatform.macOS: AppPageTransitionsBuilder(),
          TargetPlatform.windows: AppPageTransitionsBuilder(),
          TargetPlatform.linux: AppPageTransitionsBuilder(),
          TargetPlatform.fuchsia: AppPageTransitionsBuilder(),
        },
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.headlineSmall?.copyWith(fontSize: 21),
        iconTheme: IconThemeData(color: scheme.onSurface),
        actionsIconTheme: IconThemeData(color: scheme.onSurface),
      ),
      cardTheme: CardThemeData(
        color: scheme.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(
            color: scheme.outlineVariant.withValues(alpha: 0.55),
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        titleTextStyle: textTheme.headlineSmall,
        contentTextStyle: textTheme.bodyMedium,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surfaceContainerLowest,
        modalBackgroundColor: scheme.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
        modalElevation: 0,
        elevation: 0,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        dragHandleColor: scheme.outlineVariant,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: scheme.surfaceContainerHigh,
        selectedColor: scheme.primary,
        secondarySelectedColor: scheme.primary,
        disabledColor: scheme.surfaceContainerHigh.withValues(alpha: 0.5),
        side: BorderSide.none,
        shape: const StadiumBorder(),
        labelStyle: textTheme.labelLarge?.copyWith(
          color: scheme.onSurface,
          fontWeight: FontWeight.w600,
        ),
        secondaryLabelStyle: textTheme.labelLarge?.copyWith(
          color: scheme.onPrimary,
          fontWeight: FontWeight.w600,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        showCheckmark: false,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: isDark ? scheme.secondary : scheme.primary,
        foregroundColor: isDark ? scheme.onSecondary : scheme.onPrimary,
        elevation: 3,
        focusElevation: 4,
        hoverElevation: 5,
        shape: const StadiumBorder(),
        extendedTextStyle: textTheme.labelLarge?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          disabledBackgroundColor: scheme.surfaceContainerHigh,
          disabledForegroundColor: scheme.onSurfaceVariant,
          // ⚠️ Hauteur seulement : `Size.fromHeight(54)` vaut
          // `Size(double.infinity, 54)` et force une largeur infinie.
          // Dans une Row, une AppBar ou les actions d'un dialogue (largeur
          // non bornée), cela provoque « RenderBox was not laid out » et le
          // bouton disparaît. Pour un bouton pleine largeur, l'écran doit
          // l'envelopper explicitement dans un `SizedBox(width: double.infinity)`.
          minimumSize: const Size(0, 54),
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: textTheme.labelLarge?.copyWith(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: scheme.onSurface,
          // Même précaution que pour `filledButtonTheme` : hauteur seule,
          // jamais `Size.fromHeight` (largeur infinie).
          minimumSize: const Size(0, 52),
          side: BorderSide(
            color: scheme.outlineVariant.withValues(alpha: 0.9),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: isDark ? scheme.secondary : scheme.secondary,
          textStyle: textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: scheme.onSurface,
          highlightColor: scheme.primary.withValues(alpha: 0.08),
        ),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: scheme.surfaceContainerLowest,
        isDense: false,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 16,
        ),
        hintStyle: textTheme.bodyMedium?.copyWith(
          color: scheme.onSurfaceVariant.withValues(alpha: 0.75),
        ),
        labelStyle: textTheme.bodyMedium?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
        floatingLabelStyle: textTheme.bodySmall?.copyWith(
          color: scheme.secondary,
          fontWeight: FontWeight.w600,
        ),
        prefixIconColor: scheme.onSurfaceVariant,
        suffixIconColor: scheme.onSurfaceVariant,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: scheme.outlineVariant.withValues(alpha: 0.7),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: scheme.outlineVariant.withValues(alpha: 0.7),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.secondary, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.error, width: 1.2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.error, width: 1.6),
        ),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: scheme.onSurfaceVariant,
        textColor: scheme.onSurface,
        titleTextStyle: textTheme.titleMedium,
        subtitleTextStyle: textTheme.bodySmall?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 4,
        ),
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant.withValues(alpha: 0.7),
        thickness: 1,
        space: 1,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: scheme.secondary,
        linearTrackColor: scheme.surfaceContainerHigh,
        circularTrackColor: scheme.surfaceContainerHigh,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: snackBackground,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: snackForeground,
          fontSize: 14,
        ),
        actionTextColor: isDark ? AppColors.terracottaInk : AppColors.terracottaSoft,
        behavior: SnackBarBehavior.floating,
        elevation: 6,
        insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: isDark ? AppColors.ivoryStrong : AppColors.greenDeep,
          borderRadius: BorderRadius.circular(8),
        ),
        textStyle: textTheme.bodySmall?.copyWith(
          color: isDark ? AppColors.charcoal : AppColors.ivoryStrong,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 72,
        elevation: 0,
        backgroundColor: scheme.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
        indicatorColor: scheme.primaryContainer,
        indicatorShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            size: 23,
            color: states.contains(WidgetState.selected)
                ? scheme.primary
                : scheme.onSurfaceVariant,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => textTheme.labelSmall?.copyWith(
            fontSize: 11.5,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w600,
            color: states.contains(WidgetState.selected)
                ? scheme.primary
                : scheme.onSurfaceVariant,
            letterSpacing: 0.1,
          ),
        ),
      ),
      navigationRailTheme: NavigationRailThemeData(
        elevation: 0,
        backgroundColor: scheme.surfaceContainerLowest,
        indicatorColor: scheme.primaryContainer,
        indicatorShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        selectedIconTheme: IconThemeData(
          color: scheme.primary,
          size: 22,
        ),
        unselectedIconTheme: IconThemeData(
          color: scheme.onSurfaceVariant,
          size: 22,
        ),
        selectedLabelTextStyle: textTheme.labelMedium?.copyWith(
          color: scheme.primary,
          fontWeight: FontWeight.w700,
        ),
        unselectedLabelTextStyle: textTheme.labelMedium?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? scheme.primaryContainer
                : Colors.transparent,
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? scheme.onPrimaryContainer
                : scheme.onSurfaceVariant,
          ),
          side: WidgetStatePropertyAll(
            BorderSide(
              color: scheme.outlineVariant.withValues(alpha: 0.7),
            ),
          ),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
          textStyle: WidgetStatePropertyAll(
            textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: scheme.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
        elevation: 8,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        textStyle: textTheme.bodyMedium,
      ),
      scrollbarTheme: ScrollbarThemeData(
        thickness: const WidgetStatePropertyAll(6),
        radius: const Radius.circular(999),
        thumbColor: WidgetStatePropertyAll(
          scheme.outline.withValues(alpha: 0.35),
        ),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: scheme.secondary,
        selectionColor: scheme.secondary.withValues(alpha: 0.25),
        selectionHandleColor: scheme.secondary,
      ),
    );
  }

  static TextTheme _textTheme(TextTheme base, Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final bodyColor = isDark ? AppColors.ivory : AppColors.charcoal;
    final headingColor = isDark ? AppColors.ivoryStrong : AppColors.green;

    final inter = GoogleFonts.interTextTheme(base).apply(
      bodyColor: bodyColor,
      displayColor: headingColor,
    );

    return inter.copyWith(
      displaySmall: GoogleFonts.fraunces(
        fontSize: 44,
        fontWeight: FontWeight.w600,
        color: headingColor,
        height: 1.02,
        letterSpacing: -1.1,
      ),
      headlineLarge: GoogleFonts.fraunces(
        fontSize: 34,
        fontWeight: FontWeight.w600,
        color: headingColor,
        height: 1.1,
        letterSpacing: -0.7,
      ),
      headlineMedium: GoogleFonts.fraunces(
        fontSize: 28,
        fontWeight: FontWeight.w600,
        color: headingColor,
        height: 1.15,
        letterSpacing: -0.4,
      ),
      headlineSmall: GoogleFonts.fraunces(
        fontSize: 22,
        fontWeight: FontWeight.w600,
        color: headingColor,
        height: 1.2,
        letterSpacing: -0.2,
      ),
      titleLarge: GoogleFonts.fraunces(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: headingColor,
        height: 1.25,
      ),
      titleMedium: GoogleFonts.inter(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: bodyColor,
        height: 1.35,
      ),
      titleSmall: GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: bodyColor,
        height: 1.35,
      ),
      bodyLarge: inter.bodyLarge?.copyWith(fontSize: 17, height: 1.55),
      bodyMedium: inter.bodyMedium?.copyWith(fontSize: 15, height: 1.5),
      bodySmall: inter.bodySmall?.copyWith(fontSize: 13, height: 1.45),
      labelLarge: GoogleFonts.inter(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: bodyColor,
        height: 1.2,
      ),
      labelMedium: GoogleFonts.inter(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: bodyColor,
        height: 1.2,
        letterSpacing: 0.1,
      ),
      labelSmall: GoogleFonts.inter(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: bodyColor,
        height: 1.2,
        letterSpacing: 0.4,
      ),
    );
  }
}
