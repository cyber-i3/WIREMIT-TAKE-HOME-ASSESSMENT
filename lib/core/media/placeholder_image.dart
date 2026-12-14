import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// Draws a plain PNG to stand in for a photo when there's no camera
/// (simulators). It goes through the same encrypt/save path as a real one.
Future<Uint8List> placeholderPhoto(String label) async {
  const size = Size(640, 440);
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  canvas.drawRect(Offset.zero & size, Paint()..color = const Color(0xFFDCE1E7));
  canvas.drawRRect(
    RRect.fromRectAndRadius(
      const Rect.fromLTWH(40, 60, 180, 220),
      const Radius.circular(12),
    ),
    Paint()..color = const Color(0xFFB9C2CB),
  );
  final text = TextPainter(
    text: TextSpan(
      text: label,
      style: const TextStyle(color: Color(0xFF052530), fontSize: 36),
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
