import 'package:flutter/material.dart';

import '../theme.dart';
import '../tokens.dart';

/// Pill segmented control, e.g. Passport | National ID | Licence.
class WmSegmentedControl<T> extends StatelessWidget {
  const WmSegmentedControl({
    super.key,
    required this.segments,
    required this.selected,
    required this.onChanged,
  });

  /// Value and label for each segment.
  final List<(T, String)> segments;
  final T selected;
  final ValueChanged<T>? onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.wmColors;
    // At large text sizes the labels don't fit side by side without
    // breaking mid-word, so the segments stack.
    final stacked = MediaQuery.textScalerOf(context).scale(1) >= 1.4;
    final children = [
      for (final (value, label) in segments)
        _Segment(
          label: label,
          selected: value == selected,
          onTap: onChanged == null ? null : () => onChanged!(value),
        ),
    ];
    return Container(
      padding: const EdgeInsets.all(WmSpacing.xs),
      decoration: BoxDecoration(
        border: Border.all(color: c.border),
        borderRadius: BorderRadius.circular(
          stacked ? WmRadius.card : WmRadius.pill,
        ),
      ),
      child: stacked
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            )
          : Row(
              children: [
                for (final segment in children) Expanded(child: segment),
              ],
            ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({required this.label, required this.selected, this.onTap});

  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.wmColors;
    return Semantics(
      container: true,
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: WmMotion.of(context),
          curve: WmMotion.curve,
          constraints: const BoxConstraints(minHeight: WmSizes.minTouchTarget),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(
            horizontal: WmSpacing.sm,
            vertical: WmSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: selected ? c.textPrimary : Colors.transparent,
            borderRadius: BorderRadius.circular(WmRadius.pill),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: WmTypography.caption.copyWith(
              color: selected ? c.background : c.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
