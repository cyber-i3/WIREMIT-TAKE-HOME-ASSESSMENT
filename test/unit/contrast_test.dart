import 'dart:math';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:wm_ui/wm_ui.dart';

/// WCAG 2.x contrast ratio.
double contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return (max(la, lb) + 0.05) / (min(la, lb) + 0.05);
}

void main() {
  for (final (name, c) in [
    ('light', WmColors.light),
    ('dark', WmColors.dark),
  ]) {
    group('$name palette meets WCAG AA', () {
      // Text pairs that appear in the app: 4.5:1.
      final text = {
        'text primary on background': (c.textPrimary, c.background),
        'text primary on surface': (c.textPrimary, c.surface),
        'text primary on muted surface': (c.textPrimary, c.surfaceMuted),
        'text secondary on background': (c.textSecondary, c.background),
        'text secondary on surface': (c.textSecondary, c.surface),
        'text secondary on muted surface': (c.textSecondary, c.surfaceMuted),
        'primary text on background': (c.primaryText, c.background),
        'on primary on primary': (c.onPrimary, c.primary),
        'on primary on primary pressed': (c.onPrimary, c.primaryPressed),
        'success on success surface': (c.success, c.successSurface),
        'warning on warning surface': (c.warning, c.warningSurface),
        'error on error surface': (c.error, c.errorSurface),
        'error on background': (c.error, c.background),
        'on card face on card face': (c.onCardFace, c.cardFace),
      };
      for (final MapEntry(key: label, value: (fg, bg)) in text.entries) {
        test(label, () => expect(contrast(fg, bg), greaterThanOrEqualTo(4.5)));
      }

      // Input outlines and other UI parts only need 3:1.
      test('strong border on background', () {
        expect(contrast(c.borderStrong, c.background), greaterThanOrEqualTo(3));
      });
    });
  }
}
