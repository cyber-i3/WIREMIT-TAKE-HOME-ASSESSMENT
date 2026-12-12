import 'package:flutter/material.dart';

import '../icons.dart';
import '../theme.dart';
import '../tokens.dart';

enum WmChipStatus { pending, paid, active, failed, cancelled }

/// Status chip. Each status has an icon too, not just a colour.
class WmStatusChip extends StatelessWidget {
  const WmStatusChip(this.status, {super.key, this.label});

  final WmChipStatus status;

  final String? label;

  @override
  Widget build(BuildContext context) {
    final c = context.wmColors;
    final (foreground, background, glyph, defaultLabel) = switch (status) {
      WmChipStatus.pending => (
        c.warning,
        c.warningSurface,
        WmIconGlyph.clock,
        'Pending',
      ),
      WmChipStatus.paid => (
        c.success,
        c.successSurface,
        WmIconGlyph.check,
        'Paid',
      ),
      WmChipStatus.active => (
        c.success,
        c.successSurface,
        WmIconGlyph.check,
        'Active',
      ),
      WmChipStatus.failed => (
        c.error,
        c.errorSurface,
        WmIconGlyph.close,
        'Failed',
      ),
      WmChipStatus.cancelled => (
        c.textSecondary,
        c.surfaceMuted,
        WmIconGlyph.minus,
        'Cancelled',
      ),
    };
    final text = label ?? defaultLabel;

    return Semantics(
      label: 'Status: $text',
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(WmRadius.pill),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            WmSpacing.sm,
            WmSpacing.xs,
            WmSpacing.md,
            WmSpacing.xs,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              WmIcon(glyph, color: foreground, size: 16),
              const SizedBox(width: WmSpacing.xs),
              Flexible(
                child: Text(
                  text,
                  style: WmTypography.caption.copyWith(
                    color: foreground,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
