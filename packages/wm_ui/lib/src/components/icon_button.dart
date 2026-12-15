import 'package:flutter/material.dart';

import '../icons.dart';
import '../theme.dart';
import '../tokens.dart';

/// Icon-only button with a 48 x 48 touch target and a label for screen
/// readers. [filled] draws the round grey background from the wireframes.
class WmIconButton extends StatelessWidget {
  const WmIconButton({
    super.key,
    required this.glyph,
    required this.semanticLabel,
    required this.onPressed,
    this.filled = false,
  });

  final WmIconGlyph glyph;
  final String semanticLabel;
  final VoidCallback? onPressed;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final c = context.wmColors;
    return Semantics(
      container: true,
      button: true,
      label: semanticLabel,
      enabled: onPressed != null,
      child: Tooltip(
        message: semanticLabel,
        excludeFromSemantics: true,
        child: InkResponse(
          onTap: onPressed,
          radius: WmSizes.minTouchTarget / 2,
          child: SizedBox.square(
            dimension: WmSizes.minTouchTarget,
            child: Center(
              child: Container(
                width: filled ? WmSizes.minTouchTarget : null,
                height: filled ? WmSizes.minTouchTarget : null,
                alignment: Alignment.center,
                decoration: filled
                    ? BoxDecoration(
                        color: c.surfaceMuted,
                        shape: BoxShape.circle,
                      )
                    : null,
                child: WmIcon(
                  glyph,
                  color: onPressed == null ? c.textSecondary : c.textPrimary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
