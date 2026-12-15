import 'package:flutter/material.dart';

import '../icons.dart';
import '../theme.dart';
import '../tokens.dart';

/// List row: leading avatar, title/subtitle, trailing content.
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
    this.horizontalPadding = WmSpacing.screen,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;
  final String? semanticLabel;
  final double horizontalPadding;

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
        padding: EdgeInsets.symmetric(
          horizontal: horizontalPadding,
          vertical: WmSpacing.md,
        ),
        child: Row(
          children: [
            if (leading != null) ...[
              leading!,
              const SizedBox(width: WmSpacing.md),
            ],
            Expanded(child: body),
          ],
        ),
      ),
    );

    return Semantics(
      container: true,
      label: semanticLabel,
      button: onTap != null,
      excludeSemantics: semanticLabel != null,
      onTap: onTap,
      child: onTap == null ? row : InkWell(onTap: onTap, child: row),
    );
  }
}

/// Round avatar with initials ("RM") or an icon.
class WmAvatar extends StatelessWidget {
  const WmAvatar({super.key, this.initials, this.glyph, this.size = 40})
    : assert(initials != null || glyph != null);

  final String? initials;
  final WmIconGlyph? glyph;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.wmColors;
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: c.surfaceMuted,
          shape: BoxShape.circle,
        ),
        child: glyph != null
            ? WmIcon(glyph!, color: c.textPrimary)
            // Initials stay inside the circle at any text size.
            : FittedBox(
                child: Padding(
                  padding: const EdgeInsets.all(WmSpacing.xs),
                  child: Text(
                    initials!,
                    style: WmTypography.caption.copyWith(
                      color: c.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}
