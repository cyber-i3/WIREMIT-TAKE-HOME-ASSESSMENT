import 'package:flutter/material.dart';

/// App bar title. App bars have a fixed height, so at large text sizes a
/// long title would be cut off; this shrinks it to fit instead.
class WmScreenTitle extends StatelessWidget {
  const WmScreenTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return FittedBox(fit: BoxFit.scaleDown, child: Text(text, maxLines: 1));
  }
}
