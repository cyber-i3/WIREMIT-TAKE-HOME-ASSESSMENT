import 'package:flutter/material.dart';

import '../theme.dart';
import '../tokens.dart';

/// Three bars and "Step 1 of 3: Identity document".
class WmStepIndicator extends StatelessWidget {
  const WmStepIndicator({
    super.key,
    required this.current,
    required this.total,
    required this.label,
  });

  /// 1-based.
  final int current;
  final int total;
  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.wmColors;
    final text = 'Step $current of $total: $label';
    return Semantics(
      label: text,
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              for (var i = 1; i <= total; i++) ...[
                if (i > 1) const SizedBox(width: WmSpacing.xs),
                Expanded(
                  child: AnimatedContainer(
                    duration: WmMotion.of(context),
                    curve: WmMotion.curve,
                    height: 4,
                    decoration: BoxDecoration(
                      color: i <= current ? c.textPrimary : c.surfaceMuted,
                      borderRadius: BorderRadius.circular(WmRadius.pill),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: WmSpacing.sm),
          Text(
            text,
            style: WmTypography.caption.copyWith(color: c.textSecondary),
          ),
        ],
      ),
    );
  }
}
