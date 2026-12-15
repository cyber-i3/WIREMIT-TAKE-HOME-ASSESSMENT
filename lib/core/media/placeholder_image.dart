import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:wm_ui/wm_ui.dart';

/// Draws a plain PNG to stand in for a photo when there's no camera
/// (simulators). It goes through the same encrypt/save path as a real one.
Future<Uint8List> placeholderPhoto(String label) async {
  const size = Size(640, 440);
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  // Always the light colours: it's a stand-in photo, not part of the UI.
  const colors = WmColors.light;
  canvas.drawRect(Offset.zero & size, Paint()..color = colors.border);
  canvas.drawRRect(
    RRect.fromRectAndRadius(
      const Rect.fromLTWH(40, 60, 180, 220),
      const Radius.circular(WmRadius.card),
    ),
    Paint()..color = colors.borderStrong,
  );
  final text = TextPainter(
    text: TextSpan(
      text: label,
      style: WmTypography.display.copyWith(color: colors.textPrimary),
    ),
    textDirection: TextDirection.ltr,
  )..layout(maxWidth: 360);
  text.paint(canvas, const Offset(250, 140));
  text.dispose();

  final image = await recorder.endRecording().toImage(
    size.width.toInt(),
    size.height.toInt(),
  );
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  return data!.buffer.asUint8List();
}
