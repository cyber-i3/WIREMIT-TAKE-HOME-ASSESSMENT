import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../icons.dart';
import '../theme.dart';
import '../tokens.dart';

/// Label above, error below.
class WmTextField extends StatelessWidget {
  const WmTextField({
    super.key,
    required this.label,
    this.controller,
    this.hint,
    this.errorText,
    this.keyboardType,
    this.inputFormatters,
    this.onChanged,
  });

  final String label;
  final TextEditingController? controller;
  final String? hint;

  final String? errorText;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.wmColors;
    final error = errorText;

    OutlineInputBorder outline(Color color, double width) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(WmRadius.input),
      borderSide: BorderSide(color: color, width: width),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Merge so the label is read with the field.
        MergeSemantics(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                label,
                style: WmTypography.caption.copyWith(
                  color: c.textPrimary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: WmSpacing.sm),
              TextField(
                controller: controller,
                keyboardType: keyboardType,
                inputFormatters: inputFormatters,
                onChanged: onChanged,
                style: WmTypography.body.copyWith(color: c.textPrimary),
                cursorColor: c.primaryText,
                decoration: InputDecoration(
                  hintText: hint,
                  hintStyle: WmTypography.body.copyWith(color: c.textSecondary),
                  filled: true,
                  fillColor: c.surface,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: WmSpacing.lg,
                    vertical: WmSpacing.md,
                  ),
                  enabledBorder: outline(
                    error != null ? c.error : c.borderStrong,
                    1,
                  ),
                  focusedBorder: outline(
                    error != null ? c.error : c.primaryText,
                    2,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (error != null)
          Padding(
            padding: const EdgeInsets.only(top: WmSpacing.sm),
            // Announce the error when it appears.
            child: Semantics(
              liveRegion: true,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  WmIcon(WmIconGlyph.alert, color: c.error, size: 18),
                  const SizedBox(width: WmSpacing.xs),
                  Expanded(
                    child: Text(
                      error,
                      style: WmTypography.caption.copyWith(color: c.error),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
