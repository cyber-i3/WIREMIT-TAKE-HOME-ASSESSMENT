import 'package:flutter/material.dart';

import '../icons.dart';
import '../theme.dart';
import '../tokens.dart';

enum WmTagState { idle, active, done }

/// Small outline pill for capture tips and liveness checks
/// ("No glare", "✓ Blink").
class WmTag extends StatelessWidget {
  const WmTag(this.label, {super.key, this.state = WmTagState.idle});

  final String label;
  final WmTagState state;

  @override
  Widget build(BuildContext context) {
    final c = context.wmColors;
    final (background, border, foreground) = switch (state) {
      WmTagState.idle => (Colors.transparent, c.borderStrong, c.textPrimary),
      WmTagState.active => (c.textPrimary, c.textPrimary, c.background),
      WmTagState.done => (c.surfaceMuted, c.surfaceMuted, c.textPrimary),
    };
    final status = switch (state) {
      WmTagState.idle => '',
      WmTagState.active => ', current',
      WmTagState.done => ', done',
    };
    return Semantics(
      container: true,
      label: '$label$status',
      excludeSemantics: true,
      child: AnimatedContainer(
        duration: WmMotion.of(context),
        curve: WmMotion.curve,
        padding: const EdgeInsets.symmetric(
          horizontal: WmSpacing.md,
          vertical: WmSpacing.xs,
        ),
        decoration: BoxDecoration(
          color: background,
          border: Border.all(color: border),
          borderRadius: BorderRadius.circular(WmRadius.pill),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (state == WmTagState.done) ...[
              WmIcon(WmIconGlyph.check, color: c.success, size: 16),
              const SizedBox(width: WmSpacing.xs),
            ],
            Flexible(
              child: Text(
                label,
                style: WmTypography.caption.copyWith(
                  color: foreground,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
