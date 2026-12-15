import 'package:flutter/material.dart';

import '../theme.dart';
import '../tokens.dart';

/// Amount with tabular figures.
///
/// Poppins doesn't have tabular digits (no tnum, the 1 is much narrower
/// than the 4), so each digit gets a fixed-width cell instead.
class WmAmountDisplay extends StatelessWidget {
  const WmAmountDisplay({
    super.key,
    required this.text,
    required this.semanticLabel,
    this.style = WmTypography.display,
    this.color,
    this.hidden = false,
  });

  /// Already formatted.
  final String text;

  /// Read by screen readers.
  final String semanticLabel;
  final TextStyle style;
  final Color? color;

  /// Shows dots instead (hidden balance).
  final bool hidden;

  static const _hiddenText = '••••••';

  @override
  Widget build(BuildContext context) {
    final resolved = style.copyWith(
      color: color ?? context.wmColors.textPrimary,
    );
    final scaler = MediaQuery.textScalerOf(context);
    final cell = _digitCellWidth(resolved, scaler);
    final shown = hidden ? _hiddenText : text;

    return Semantics(
      container: true,
      label: hidden ? 'Amount hidden' : semanticLabel,
      excludeSemantics: true,
      // Shrink instead of clipping at large text sizes.
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: AlignmentDirectional.centerStart,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final char in shown.characters)
              if (_isDigit(char))
                SizedBox(
                  width: cell,
                  child: Text(
                    char,
                    style: resolved,
                    textAlign: TextAlign.center,
                  ),
                )
              else
                Text(char, style: resolved),
          ],
        ),
      ),
    );
  }

  static bool _isDigit(String char) =>
      char.length == 1 && char.codeUnitAt(0) >= 48 && char.codeUnitAt(0) <= 57;

  // Cached so list rows don't re-measure text on every build.
  static final Map<(TextStyle, double), double> _cache = {};

  static double _digitCellWidth(TextStyle style, TextScaler scaler) {
    final key = (style, scaler.scale(style.fontSize ?? 14));
    return _cache.putIfAbsent(key, () {
      var widest = 0.0;
      for (var digit = 0; digit <= 9; digit++) {
        final painter = TextPainter(
          text: TextSpan(text: '$digit', style: style),
          textDirection: TextDirection.ltr,
          textScaler: scaler,
        )..layout();
        if (painter.width > widest) widest = painter.width;
        painter.dispose();
      }
      return widest;
    });
  }
}
