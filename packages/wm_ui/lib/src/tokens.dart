// All design tokens live here.
import 'package:flutter/material.dart';

/// 4 pt spacing grid.
abstract final class WmSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;

  static const double screen = 20;
}

abstract final class WmRadius {
  static const double input = 8;
  static const double card = 12;

  static const double pill = 999;
}

abstract final class WmSizes {
  static const double minTouchTarget = 48;
  static const double buttonHeight = 52;
  static const double icon = 24;
  static const double iconStroke = 1.5;
}

abstract final class WmMotion {
  static const Duration duration = Duration(milliseconds: 200);
  static const Curve curve = Curves.easeOut;

  /// Zero when reduce motion is on.
  static Duration of(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context) ? Duration.zero : duration;
}

/// Type scale. height = line height / font size.
/// Tabular figures: see WmAmountDisplay (Poppins has no tnum).
abstract final class WmTypography {
  static const String fontFamily = 'Poppins';
  static const String package = 'wm_ui';

  static const TextStyle display = TextStyle(
    fontFamily: fontFamily,
    package: package,
    fontSize: 32,
    height: 40 / 32,
    fontWeight: FontWeight.w600,
    leadingDistribution: TextLeadingDistribution.even,
  );

  static const TextStyle title = TextStyle(
    fontFamily: fontFamily,
    package: package,
    fontSize: 22,
    height: 28 / 22,
    fontWeight: FontWeight.w600,
    leadingDistribution: TextLeadingDistribution.even,
  );

  static const TextStyle heading = TextStyle(
    fontFamily: fontFamily,
    package: package,
    fontSize: 17,
    height: 24 / 17,
    fontWeight: FontWeight.w500,
    leadingDistribution: TextLeadingDistribution.even,
  );

  static const TextStyle body = TextStyle(
    fontFamily: fontFamily,
    package: package,
    fontSize: 15,
    height: 22 / 15,
    fontWeight: FontWeight.w400,
    leadingDistribution: TextLeadingDistribution.even,
  );

  static const TextStyle caption = TextStyle(
    fontFamily: fontFamily,
    package: package,
    fontSize: 13,
    height: 18 / 13,
    fontWeight: FontWeight.w400,
    leadingDistribution: TextLeadingDistribution.even,
  );

  static const TextStyle button = TextStyle(
    fontFamily: fontFamily,
    package: package,
    fontSize: 15,
    height: 20 / 15,
    fontWeight: FontWeight.w600,
    leadingDistribution: TextLeadingDistribution.even,
  );
}

/// Colours, based on the current Wiremit app: green #2AC82B, slate
/// #2B4951, navy #052530, grey #E8EBF0. Text pairs are all 4.5:1 or more.
@immutable
class WmColors extends ThemeExtension<WmColors> {
  const WmColors({
    required this.primary,
    required this.primaryPressed,
    required this.onPrimary,
    required this.primaryText,
    required this.background,
    required this.surface,
    required this.surfaceMuted,
    required this.textPrimary,
    required this.textSecondary,
    required this.border,
    required this.borderStrong,
    required this.success,
    required this.successSurface,
    required this.warning,
    required this.warningSurface,
    required this.error,
    required this.errorSurface,
    required this.cardFace,
    required this.onCardFace,
  });

  /// White on the green is only 2.2:1, navy on it is 7.2:1.
  static const light = WmColors(
    primary: Color(0xFF2AC82B),
    primaryPressed: Color(0xFF22A923),
    onPrimary: Color(0xFF052530),
    primaryText: Color(0xFF1B6E1C),
    background: Color(0xFFFFFFFF),
    surface: Color(0xFFF5F7FA),
    surfaceMuted: Color(0xFFE8EBF0),
    textPrimary: Color(0xFF052530),
    textSecondary: Color(0xFF4A5B64),
    border: Color(0xFFDCE1E7),
    borderStrong: Color(0xFF788893),
    success: Color(0xFF1A7340),
    successSurface: Color(0xFFE2F5E3),
    warning: Color(0xFF8C5000),
    warningSurface: Color(0xFFFDF0DC),
    error: Color(0xFFB3261E),
    errorSurface: Color(0xFFFBE6E4),
    cardFace: Color(0xFF2B4951),
    onCardFace: Color(0xFFFFFFFF),
  );

  /// Dark surfaces are based on the navy instead of plain black.
  static const dark = WmColors(
    primary: Color(0xFF2AC82B),
    primaryPressed: Color(0xFF4BD64C),
    onPrimary: Color(0xFF052530),
    primaryText: Color(0xFF45D246),
    background: Color(0xFF03161D),
    surface: Color(0xFF0A2129),
    surfaceMuted: Color(0xFF143039),
    textPrimary: Color(0xFFEEF4F6),
    textSecondary: Color(0xFFA3B5BC),
    border: Color(0xFF1D3842),
    borderStrong: Color(0xFF6A828C),
    success: Color(0xFF5DD87A),
    successSurface: Color(0xFF0F3020),
    warning: Color(0xFFF2B755),
    warningSurface: Color(0xFF3A2A0E),
    error: Color(0xFFFF8C82),
    errorSurface: Color(0xFF3D1A17),
    cardFace: Color(0xFF2B4951),
    onCardFace: Color(0xFFFFFFFF),
  );

  final Color primary;
  final Color primaryPressed;

  final Color onPrimary;

  /// Green for text/outlines on a surface (the bright one fails there).
  final Color primaryText;
  final Color background;
  final Color surface;

  final Color surfaceMuted;
  final Color textPrimary;
  final Color textSecondary;

  /// Dividers.
  final Color border;

  /// Input outlines (3:1).
  final Color borderStrong;
  final Color success;
  final Color successSurface;
  final Color warning;
  final Color warningSurface;
  final Color error;
  final Color errorSurface;

  /// Payment card background.
  final Color cardFace;
  final Color onCardFace;

  @override
  WmColors copyWith({
    Color? primary,
    Color? primaryPressed,
    Color? onPrimary,
    Color? primaryText,
    Color? background,
    Color? surface,
    Color? surfaceMuted,
    Color? textPrimary,
    Color? textSecondary,
    Color? border,
    Color? borderStrong,
    Color? success,
    Color? successSurface,
    Color? warning,
    Color? warningSurface,
    Color? error,
    Color? errorSurface,
    Color? cardFace,
    Color? onCardFace,
  }) {
    return WmColors(
      primary: primary ?? this.primary,
      primaryPressed: primaryPressed ?? this.primaryPressed,
      onPrimary: onPrimary ?? this.onPrimary,
      primaryText: primaryText ?? this.primaryText,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceMuted: surfaceMuted ?? this.surfaceMuted,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      border: border ?? this.border,
      borderStrong: borderStrong ?? this.borderStrong,
      success: success ?? this.success,
      successSurface: successSurface ?? this.successSurface,
      warning: warning ?? this.warning,
      warningSurface: warningSurface ?? this.warningSurface,
      error: error ?? this.error,
      errorSurface: errorSurface ?? this.errorSurface,
      cardFace: cardFace ?? this.cardFace,
      onCardFace: onCardFace ?? this.onCardFace,
    );
  }

  @override
  WmColors lerp(WmColors? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return WmColors(
      primary: mix(primary, other.primary),
      primaryPressed: mix(primaryPressed, other.primaryPressed),
      onPrimary: mix(onPrimary, other.onPrimary),
      primaryText: mix(primaryText, other.primaryText),
      background: mix(background, other.background),
      surface: mix(surface, other.surface),
      surfaceMuted: mix(surfaceMuted, other.surfaceMuted),
      textPrimary: mix(textPrimary, other.textPrimary),
      textSecondary: mix(textSecondary, other.textSecondary),
      border: mix(border, other.border),
      borderStrong: mix(borderStrong, other.borderStrong),
      success: mix(success, other.success),
      successSurface: mix(successSurface, other.successSurface),
      warning: mix(warning, other.warning),
      warningSurface: mix(warningSurface, other.warningSurface),
      error: mix(error, other.error),
      errorSurface: mix(errorSurface, other.errorSurface),
      cardFace: mix(cardFace, other.cardFace),
      onCardFace: mix(onCardFace, other.onCardFace),
    );
  }
}
