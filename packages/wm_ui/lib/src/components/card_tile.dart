import 'package:flutter/material.dart';

import '../icons.dart';
import '../theme.dart';
import '../tokens.dart';

/// Payment card. Gets the number already masked (or revealed).
class WmCardTile extends StatelessWidget {
  const WmCardTile({
    super.key,
    required this.number,
    required this.expiry,
    required this.holderName,
    required this.semanticLabel,
    this.network = 'VISA',
    this.cvv,
    this.badge,
  });

  final String number;

  /// MM/YY
  final String expiry;
  final String holderName;
  final String network;
  final String semanticLabel;

  /// Only passed while details are revealed.
  final String? cvv;

  /// e.g. "In Google Wallet"
  final String? badge;

  @override
  Widget build(BuildContext context) {
    final c = context.wmColors;
    final onCard = c.onCardFace;
    final caption = WmTypography.caption.copyWith(color: onCard);

    return Semantics(
      label: badge == null ? semanticLabel : '$semanticLabel, $badge',
      excludeSemantics: true,
      child: Container(
        decoration: BoxDecoration(
          color: c.cardFace,
          borderRadius: BorderRadius.circular(WmRadius.card),
        ),
        padding: const EdgeInsets.all(WmSpacing.screen),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'wiremit',
                    style: WmTypography.heading.copyWith(color: onCard),
                  ),
                ),
                Text(
                  network,
                  style: WmTypography.button.copyWith(
                    color: onCard,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
            const SizedBox(height: WmSpacing.xl),
            Text(
              number,
              style: WmTypography.title.copyWith(
                color: onCard,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: WmSpacing.lg),
            // Wrap so these stack at large text sizes. Full width so
            // spaceBetween can push the expiry to the right.
            SizedBox(
              width: double.infinity,
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: WmSpacing.xl,
                runSpacing: WmSpacing.xs,
                children: [
                  Text(holderName.toUpperCase(), style: caption),
                  Text(
                    cvv == null ? expiry : '$expiry   CVV $cvv',
                    style: caption,
                  ),
                ],
              ),
            ),
            if (badge != null) ...[
              const SizedBox(height: WmSpacing.md),
              _Badge(text: badge!, color: onCard),
            ],
          ],
        ),
      ),
    );
  }
}

/// Small card picture for list rows.
class WmCardThumbnail extends StatelessWidget {
  const WmCardThumbnail({super.key});

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: 48,
        height: 32,
        decoration: BoxDecoration(
          color: context.wmColors.cardFace,
          borderRadius: BorderRadius.circular(4),
        ),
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
