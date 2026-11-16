import 'package:flutter/material.dart';

import 'tokens.dart';

/// Builds Sela's light and dark [ThemeData] from [SelaTokens].
abstract final class AppTheme {
  static ThemeData light() => _build(SelaTokens.light, Brightness.light);

  static ThemeData dark() => _build(SelaTokens.dark, Brightness.dark);

  static TextTheme _textTheme(SelaTokens t) {
    TextStyle body(
      double size,
      FontWeight w,
      Color c, {
      double? height,
      List<FontFeature>? features,
    }) => TextStyle(
      fontFamily: selaFontFamily,
      fontSize: size,
      fontWeight: w,
      color: c,
      height: height,
      fontFeatures: features,
    );
    return TextTheme(
      displaySmall: SelaType.display(46, color: t.ink, height: 1),
      headlineMedium: SelaType.display(40, color: t.ink, height: 1.05),
      headlineSmall: SelaType.display(34, color: t.ink, height: 1.05),
      titleLarge: SelaType.display(29, color: t.ink, height: 1.1),
      titleMedium: SelaType.display(22, color: t.ink, height: 1.15),
      titleSmall: body(15, FontWeight.w600, t.ink),
      bodyLarge: body(16, FontWeight.w400, t.ink, height: 1.4),
      bodyMedium: body(15, FontWeight.w400, t.ink, height: 1.4),
      bodySmall: body(13, FontWeight.w400, t.inkMuted),
      labelLarge: body(14, FontWeight.w600, t.ink),
      // Times line up digit for digit.
      labelMedium: body(
        13,
        FontWeight.w500,
        t.ink,
        features: const [FontFeature.tabularFigures()],
      ),
      labelSmall: body(12, FontWeight.w500, t.inkMuted),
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
      onSecondary: SelaStamp.ink,
      secondaryContainer: t.brandSoft,
      onSecondaryContainer: t.ink,
      tertiary: SelaMascotColors.focus,
      onTertiary: SelaStamp.ink,
      error: t.danger,
      onError: t.onBrand,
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
    final buttonText = SelaType.display(17, tracking: 0.6);
    final corner = BorderRadius.circular(SelaRadii.block);
    final buttonShape = RoundedRectangleBorder(borderRadius: corner);
    OutlineInputBorder field(Color color, [double width = 1.2]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(SelaRadii.input),
          borderSide: BorderSide(color: color, width: width),
        );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      fontFamily: selaFontFamily,
      textTheme: text,
      scaffoldBackgroundColor: t.background,
      canvasColor: t.surface,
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
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(SelaRadii.card),
        ),
      ),
      listTileTheme: ListTileThemeData(
        shape: RoundedRectangleBorder(borderRadius: corner),
        iconColor: t.inkMuted,
        titleTextStyle: text.bodyLarge,
        subtitleTextStyle: text.bodySmall,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: t.surface,
        hintStyle: text.bodyMedium?.copyWith(color: t.inkMuted),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: SelaSpacing.lg,
          vertical: SelaSpacing.md,
        ),
        border: field(t.line),
        enabledBorder: field(t.line),
        focusedBorder: field(t.brand, 2),
        errorBorder: field(t.danger),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: t.surface,
        selectedColor: t.brandSoft,
        side: BorderSide(color: t.line),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(SelaRadii.pill + 2),
        ),
        labelStyle: text.labelMedium,
        padding: const EdgeInsets.symmetric(horizontal: SelaSpacing.xs),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: t.brand,
          foregroundColor: t.onBrand,
          shape: buttonShape,
          textStyle: buttonText,
          padding: const EdgeInsets.symmetric(
            horizontal: SelaSpacing.lg,
            vertical: SelaSpacing.sm,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: t.ink,
          side: BorderSide(color: t.ink, width: 1.5),
          shape: buttonShape,
          textStyle: buttonText,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: t.ink,
          shape: buttonShape,
          textStyle: buttonText,
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          shape: WidgetStatePropertyAll(buttonShape),
          side: WidgetStatePropertyAll(BorderSide(color: t.ink, width: 1.5)),
          textStyle: WidgetStatePropertyAll(buttonText),
          backgroundColor: WidgetStateProperty.resolveWith(
            (s) =>
                s.contains(WidgetState.selected) ? t.brand : Colors.transparent,
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected) ? t.onBrand : t.ink,
          ),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: t.brand,
        foregroundColor: t.onBrand,
        elevation: 0,
        focusElevation: 0,
        hoverElevation: 0,
        highlightElevation: 0,
        shape: buttonShape,
        extendedTextStyle: buttonText,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: t.surface,
        surfaceTintColor: Colors.transparent,
        dragHandleColor: t.line,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(SelaRadii.card + 4),
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: t.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(SelaRadii.card),
        ),
        titleTextStyle: text.titleLarge,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: t.chrome,
        contentTextStyle: text.bodyMedium?.copyWith(color: t.onChrome),
        actionTextColor: t.sunny,
        behavior: SnackBarBehavior.floating,
        shape: buttonShape,
      ),
      // The shell paints the bar and its cut-out tab behind this.
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        height: 62,
        indicatorColor: Colors.transparent,
        overlayColor: const WidgetStatePropertyAll(Colors.transparent),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            size: 21,
            color: states.contains(WidgetState.selected)
                ? t.ink
                : t.chromeMuted,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            fontFamily: selaDisplayFamily,
            fontSize: 14,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.3,
            fontFeatures: SelaType.caps,
            color: states.contains(WidgetState.selected)
                ? t.ink
                : t.chromeMuted,
          ),
        ),
      ),
    );
  }
}
