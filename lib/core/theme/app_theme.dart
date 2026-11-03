import 'package:flutter/material.dart';

import 'tokens.dart';

/// Builds Sela's light and dark [ThemeData] from [SelaTokens].
abstract final class AppTheme {
  static ThemeData light() => _build(SelaTokens.light, Brightness.light);

  static ThemeData dark() => _build(SelaTokens.dark, Brightness.dark);

  static TextTheme _textTheme(SelaTokens t) {
    TextStyle s(
      double size,
      FontWeight w,
      Color c, {
      double? height,
      double? tracking,
      List<FontFeature>? features,
    }) => TextStyle(
      fontFamily: selaFontFamily,
      fontSize: size,
      fontWeight: w,
      color: c,
      height: height,
      letterSpacing: tracking,
      fontFeatures: features,
    );
    return TextTheme(
      displaySmall: s(
        36,
        FontWeight.w700,
        t.ink,
        height: 1.1,
        tracking: -0.8,
      ),
      headlineSmall: s(24, FontWeight.w700, t.ink),
      titleLarge: s(20, FontWeight.w600, t.ink),
      titleMedium: s(17, FontWeight.w600, t.ink),
      titleSmall: s(15, FontWeight.w600, t.ink),
      bodyLarge: s(16, FontWeight.w400, t.ink, height: 1.4),
      bodyMedium: s(15, FontWeight.w400, t.ink, height: 1.4),
      bodySmall: s(12, FontWeight.w400, t.inkMuted),
      labelLarge: s(14, FontWeight.w600, t.ink),
      // Timeline times line up digit for digit.
      labelMedium: s(
        13,
        FontWeight.w500,
        t.ink,
        features: const [FontFeature.tabularFigures()],
      ),
      labelSmall: s(12, FontWeight.w500, t.inkMuted),
    );
  }

  static ThemeData _build(SelaTokens t, Brightness brightness) {
    final scheme = ColorScheme(
      brightness: brightness,
      primary: t.brand,
      onPrimary: t.onBrand,
      primaryContainer: t.brandSoft,
      onPrimaryContainer: t.ink,
      secondary: t.sunny,
      onSecondary: const Color(0xFF1F1D2B),
      tertiary: SelaMascotColors.focus,
      onTertiary: const Color(0xFF1F1D2B),
      error: t.danger,
      onError: Colors.white,
      surface: t.surface,
      onSurface: t.ink,
      onSurfaceVariant: t.inkMuted,
      surfaceContainerLowest: t.background,
      surfaceContainerLow: t.surface,
      surfaceContainer: t.surface,
      surfaceContainerHigh: t.surfaceAlt,
      surfaceContainerHighest: t.surfaceAlt,
      outline: t.line,
      outlineVariant: t.line,
    );
    final text = _textTheme(t);
    final cardShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(SelaRadii.card),
      side: BorderSide(color: t.line),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      fontFamily: selaFontFamily,
      textTheme: text,
      scaffoldBackgroundColor: t.background,
      dividerColor: t.line,
      dividerTheme: DividerThemeData(color: t.line, thickness: 1, space: 1),
      appBarTheme: AppBarTheme(
        backgroundColor: t.background,
        foregroundColor: t.ink,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: text.titleLarge,
      ),
      cardTheme: CardThemeData(
        color: t.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: cardShape,
      ),
      listTileTheme: ListTileThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(SelaRadii.block),
        ),
        iconColor: t.inkMuted,
        titleTextStyle: text.bodyLarge,
        subtitleTextStyle: text.bodySmall,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: t.surface,
        hintStyle: text.bodyMedium?.copyWith(color: t.inkMuted),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: SelaSpacing.xl,
          vertical: SelaSpacing.lg,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(SelaRadii.input),
          borderSide: BorderSide(color: t.line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(SelaRadii.input),
          borderSide: BorderSide(color: t.line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(SelaRadii.input),
          borderSide: BorderSide(color: t.brand, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(SelaRadii.input),
          borderSide: BorderSide(color: t.danger),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: t.background,
        selectedColor: t.brandSoft,
        side: BorderSide(color: t.line),
        shape: const StadiumBorder(),
        labelStyle: text.labelMedium,
        padding: const EdgeInsets.symmetric(horizontal: SelaSpacing.sm),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: t.brand,
          foregroundColor: t.onBrand,
          shape: const StadiumBorder(),
          textStyle: text.labelLarge,
          padding: const EdgeInsets.symmetric(
            horizontal: SelaSpacing.xl,
            vertical: SelaSpacing.md,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: t.ink,
          side: BorderSide(color: t.line),
          shape: const StadiumBorder(),
          textStyle: text.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: t.brand,
          shape: const StadiumBorder(),
          textStyle: text.labelLarge,
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: t.brand,
        foregroundColor: t.onBrand,
        elevation: 2,
        shape: const StadiumBorder(),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: t.surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(SelaRadii.card),
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: t.background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        height: 64,
        indicatorColor: t.surfaceAlt,
        indicatorShape: const StadiumBorder(),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected) ? t.ink : t.inkMuted,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => text.labelSmall?.copyWith(
            color: states.contains(WidgetState.selected) ? t.ink : t.inkMuted,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w600
                : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
