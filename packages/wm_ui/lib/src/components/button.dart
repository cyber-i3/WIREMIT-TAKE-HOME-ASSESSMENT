import 'package:flutter/material.dart';

import '../icons.dart';
import '../theme.dart';
import '../tokens.dart';

enum WmButtonVariant { primary, secondary, text }

/// Pill button. Grows with text scaling, min touch target 48.
class WmButton extends StatefulWidget {
  const WmButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = WmButtonVariant.primary,
    this.icon,
    this.isLoading = false,
    this.expand = true,
  });

  final String label;

  /// null = disabled
  final VoidCallback? onPressed;
  final WmButtonVariant variant;
  final WmIconGlyph? icon;

  final bool isLoading;

  final bool expand;

  @override
  State<WmButton> createState() => _WmButtonState();
}

class _WmButtonState extends State<WmButton> {
  bool _pressed = false;

  bool get _enabled => widget.onPressed != null && !widget.isLoading;

  @override
  Widget build(BuildContext context) {
    final c = context.wmColors;
    final (background, foreground, border) = switch (widget.variant) {
      WmButtonVariant.primary =>
        _enabled || widget.isLoading
            ? (_pressed ? c.primaryPressed : c.primary, c.onPrimary, null)
            : (c.surfaceMuted, c.textSecondary, null),
      WmButtonVariant.secondary => (
        _pressed ? c.surfaceMuted : Colors.transparent,
        _enabled ? c.primaryText : c.textSecondary,
        _enabled ? c.primaryText : c.border,
      ),
      WmButtonVariant.text => (
        _pressed ? c.surfaceMuted : Colors.transparent,
        _enabled ? c.primaryText : c.textSecondary,
        null,
      ),
    };
    final minHeight = widget.variant == WmButtonVariant.text
        ? WmSizes.minTouchTarget
        : WmSizes.buttonHeight;
    final shape = StadiumBorder(
      side: border == null
          ? BorderSide.none
          : BorderSide(color: border, width: 1.5),
    );

    final label = widget.isLoading
        ? SizedBox.square(
            dimension: 20,
            child: CircularProgressIndicator(strokeWidth: 2, color: foreground),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.icon != null) ...[
                WmIcon(widget.icon!, color: foreground),
                const SizedBox(width: WmSpacing.sm),
              ],
              Flexible(
                child: Text(
                  widget.label,
                  textAlign: TextAlign.center,
                  style: WmTypography.button.copyWith(color: foreground),
                ),
              ),
            ],
          );

    // Single semantics node; needs its own onTap since children are excluded.
    return Semantics(
      container: true,
      button: true,
      enabled: _enabled,
      label: widget.isLoading ? '${widget.label}, in progress' : widget.label,
      onTap: _enabled ? widget.onPressed : null,
      excludeSemantics: true,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: minHeight,
          minWidth: widget.expand ? double.infinity : WmSizes.minTouchTarget,
        ),
        child: AnimatedContainer(
          duration: WmMotion.of(context),
          curve: WmMotion.curve,
          decoration: ShapeDecoration(color: background, shape: shape),
          child: Material(
            type: MaterialType.transparency,
            shape: shape,
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: _enabled ? widget.onPressed : null,
              onHighlightChanged: (value) => setState(() => _pressed = value),
              // No ripple, the pressed colour is enough. Keep a focus tint.
              splashFactory: NoSplash.splashFactory,
              overlayColor: WidgetStateProperty.resolveWith(
                (states) => states.contains(WidgetState.focused)
                    ? foreground.withValues(alpha: 0.16)
                    : Colors.transparent,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: WmSpacing.xl,
                  vertical: WmSpacing.md,
                ),
                child: Center(widthFactor: 1, child: label),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
