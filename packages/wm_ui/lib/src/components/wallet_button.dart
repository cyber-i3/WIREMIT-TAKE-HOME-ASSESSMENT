import 'package:flutter/material.dart';

import '../theme.dart';
import '../tokens.dart';

enum WmWalletType { apple, google }

/// "Add to Apple Wallet" / "Add to Google Wallet".
///
/// Both Apple and Google ask for a black button with their exact wording
/// that isn't restyled to match the app, so this ignores the primary colour.
/// In a production app it would use their official artwork.
class WmWalletButton extends StatelessWidget {
  const WmWalletButton({
    super.key,
    required this.type,
    required this.onPressed,
  });

  final WmWalletType type;
  final VoidCallback? onPressed;

  static const _black = Color(0xFF000000);
  static const _white = Color(0xFFFFFFFF);

  String get label => switch (type) {
    WmWalletType.apple => 'Add to Apple Wallet',
    WmWalletType.google => 'Add to Google Wallet',
  };

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final shape = StadiumBorder(
      // Keeps the black button visible on a dark background.
      side: dark
          ? BorderSide(color: context.wmColors.borderStrong)
          : BorderSide.none,
    );

    return Semantics(
      container: true,
      button: true,
      enabled: onPressed != null,
      label: label,
      onTap: onPressed,
      excludeSemantics: true,
      child: Opacity(
        opacity: onPressed == null ? 0.5 : 1,
        child: Material(
          color: _black,
          shape: shape,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: WmSizes.buttonHeight,
                minWidth: double.infinity,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: WmSpacing.xl,
                  vertical: WmSpacing.md,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const _WalletMark(color: _white),
                    const SizedBox(width: WmSpacing.sm),
                    Flexible(
                      child: Text(
                        label,
                        textAlign: TextAlign.center,
                        style: WmTypography.button.copyWith(color: _white),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Simple wallet shape. Stands in for the official logos.
class _WalletMark extends StatelessWidget {
  const _WalletMark({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 22,
      height: 16,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border.all(color: color, width: 1.5),
          borderRadius: BorderRadius.circular(3),
        ),
        child: Align(
          alignment: const Alignment(0, -0.3),
          child: Container(height: 1.5, color: color),
        ),
      ),
    );
  }
}
