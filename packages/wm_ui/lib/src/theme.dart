import 'package:flutter/material.dart';

import 'tokens.dart';

/// Builds the app theme from the tokens. Material widgets we still use
/// (app bar, dialogs, switches, snack bars) pick up the same colours and
/// type, so nothing falls back to Material defaults.
abstract final class WmTheme {
  static ThemeData light() => _build(Brightness.light, WmColors.light);

  static ThemeData dark() => _build(Brightness.dark, WmColors.dark);

  static ThemeData _build(Brightness brightness, WmColors c) {
    final scheme = ColorScheme(
      brightness: brightness,
      // Material widgets we use (radio, switch, progress) draw "primary" as
      // a small mark on a surface, so they get the text-safe green.
      primary: c.primaryText,
      onPrimary: c.background,
      secondary: c.primaryText,
      onSecondary: c.background,
      error: c.error,
      onError: c.surface,
      surface: c.surface,
      onSurface: c.textPrimary,
      onSurfaceVariant: c.textSecondary,
      surfaceContainerHighest: c.surfaceMuted,
      outline: c.borderStrong,
      outlineVariant: c.border,
    );

    TextStyle colored(TextStyle style, Color color) => style.copyWith(color: color);

    final textTheme = TextTheme(
      displaySmall: colored(WmTypography.display, c.textPrimary),
      titleLarge: colored(WmTypography.title, c.textPrimary),
      titleMedium: colored(WmTypography.heading, c.textPrimary),
      bodyLarge: colored(WmTypography.body, c.textPrimary),
      bodyMedium: colored(WmTypography.body, c.textPrimary),
      bodySmall: colored(WmTypography.caption, c.textSecondary),
      labelLarge: colored(WmTypography.button, c.textPrimary),
      labelMedium: colored(WmTypography.caption, c.textSecondary),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      fontFamily: WmTypography.fontFamily,
      package: WmTypography.package,
      textTheme: textTheme,
      scaffoldBackgroundColor: c.background,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      iconTheme: IconThemeData(color: c.textPrimary, size: WmSizes.icon),
      dividerTheme: DividerThemeData(color: c.border, thickness: 1, space: 1),
      appBarTheme: AppBarTheme(
        backgroundColor: c.background,
        foregroundColor: c.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: colored(WmTypography.heading, c.textPrimary),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: c.textPrimary,
        contentTextStyle: colored(WmTypography.body, c.surface),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(WmRadius.input),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: c.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(WmRadius.card),
        ),
        titleTextStyle: colored(WmTypography.title, c.textPrimary),
        contentTextStyle: colored(WmTypography.body, c.textSecondary),
      ),
      extensions: [c],
    );
  }
}

/// Short access to the colour tokens: `context.wmColors.primary`.
extension WmThemeContext on BuildContext {
  WmColors get wmColors => Theme.of(this).extension<WmColors>()!;
}
