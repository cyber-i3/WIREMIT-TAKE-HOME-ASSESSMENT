import 'package:flutter/material.dart';

import '../icons.dart';
import '../theme.dart';
import '../tokens.dart';

/// Payment card. Gets the number already masked (or revealed).
class WmCardTile extends StatelessWidget {
  const WmCardTile({
    super.key,
    required this.name,
    required this.number,
    required this.expiry,
    required this.holderName,
    required this.semanticLabel,
    this.badge,
    this.onTap,
  });

  final String name;

  final String number;

  /// MM/YY
  final String expiry;
  final String holderName;

  final String semanticLabel;

  /// e.g. "In Google Wallet"
  final String? badge;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.wmColors;
    final onCard = c.onCardFace;
    final caption = WmTypography.caption.copyWith(color: onCard);

    final content = Padding(
      padding: const EdgeInsets.all(WmSpacing.screen),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  name,
                  style: WmTypography.heading.copyWith(color: onCard),
                ),
              ),
              WmIcon(WmIconGlyph.card, color: onCard),
            ],
          ),
          const SizedBox(height: WmSpacing.xl),
          Text(
            number,
            style: WmTypography.title.copyWith(color: onCard, letterSpacing: 1),
          ),
          const SizedBox(height: WmSpacing.lg),
          // Wrap so these stack at large text sizes.
          Wrap(
            spacing: WmSpacing.xl,
            runSpacing: WmSpacing.sm,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(holderName, style: caption),
              Text('Expires $expiry', style: caption),
              if (badge != null) _Badge(text: badge!, color: onCard),
            ],
          ),
        ],
      ),
    );

    return Semantics(
      label: badge == null ? semanticLabel : '$semanticLabel, $badge',
      button: onTap != null,
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: c.cardFace,
        borderRadius: BorderRadius.circular(WmRadius.card),
        clipBehavior: Clip.antiAlias,
        child: onTap == null ? content : InkWell(onTap: onTap, child: content),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(color: color),
        borderRadius: BorderRadius.circular(WmRadius.pill),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: WmSpacing.sm + 2,
          vertical: 2,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            WmIcon(WmIconGlyph.check, color: color, size: 16),
            const SizedBox(width: WmSpacing.xs),
            Flexible(
              child: Text(
                text,
                style: WmTypography.caption.copyWith(
                  color: color,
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
