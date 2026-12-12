import 'package:flutter/material.dart';

import '../icons.dart';
import '../theme.dart';
import '../tokens.dart';

/// List row: icon, title/subtitle, trailing content.
///
/// At large text sizes the trailing part moves under the title so the
/// title doesn't get squeezed on small phones.
class WmListRow extends StatelessWidget {
  const WmListRow({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.semanticLabel,
  });

  final String title;
  final String? subtitle;
  final WmIconGlyph? leading;
  final Widget? trailing;
  final VoidCallback? onTap;

  final String? semanticLabel;

  static const double _stackAboveScale = 1.4;

  @override
  Widget build(BuildContext context) {
    final c = context.wmColors;
    final stacked =
        MediaQuery.textScalerOf(context).scale(1) >= _stackAboveScale;

    final texts = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: WmTypography.body.copyWith(color: c.textPrimary)),
        if (subtitle != null)
          Text(
            subtitle!,
            style: WmTypography.caption.copyWith(color: c.textSecondary),
          ),
      ],
    );

    final body = stacked
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              texts,
              if (trailing != null) ...[
                const SizedBox(height: WmSpacing.xs),
                trailing!,
              ],
            ],
          )
        : Row(
            children: [
              Expanded(child: texts),
              if (trailing != null) ...[
                const SizedBox(width: WmSpacing.md),
                trailing!,
              ],
            ],
          );

    final row = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 64),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: WmSpacing.screen,
          vertical: WmSpacing.md,
        ),
        child: Row(
          children: [
            if (leading != null) ...[
              DecoratedBox(
                decoration: BoxDecoration(
                  color: c.surfaceMuted,
                  shape: BoxShape.circle,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(WmSpacing.sm),
                  child: WmIcon(leading!, color: c.textPrimary),
                ),
              ),
              const SizedBox(width: WmSpacing.md),
            ],
            Expanded(child: body),
          ],
        ),
      ),
    );

    return Semantics(
      label: semanticLabel,
      button: onTap != null,
      excludeSemantics: semanticLabel != null,
      onTap: onTap,
      child: onTap == null ? row : InkWell(onTap: onTap, child: row),
    );
  }
}
