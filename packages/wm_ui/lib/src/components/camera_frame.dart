import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme.dart';
import '../tokens.dart';

/// Document frame: the camera preview (or a placeholder) with corner
/// brackets showing where the document should go.
class WmDocumentFrame extends StatelessWidget {
  const WmDocumentFrame({
    super.key,
    required this.child,
    this.aspectRatio = 1.4,
  });

  final Widget child;
  final double aspectRatio;

  @override
  Widget build(BuildContext context) {
    final c = context.wmColors;
    return AspectRatio(
      aspectRatio: aspectRatio,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(WmRadius.card),
        child: Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(color: c.surfaceMuted, child: child),
            IgnorePointer(
              child: CustomPaint(painter: _CornersPainter(c.textPrimary)),
            ),
          ],
        ),
      ),
    );
  }
}

class _CornersPainter extends CustomPainter {
  _CornersPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const inset = 16.0;
    const arm = 28.0;
    final paint = Paint()
      ..color = color
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final l = inset, t = inset, r = size.width - inset, b = size.height - inset;
    for (final (x, y, dx, dy) in [
      (l, t, 1.0, 1.0),
      (r, t, -1.0, 1.0),
      (l, b, 1.0, -1.0),
      (r, b, -1.0, -1.0),
    ]) {
      canvas
        ..drawLine(Offset(x, y), Offset(x + arm * dx, y), paint)
        ..drawLine(Offset(x, y), Offset(x, y + arm * dy), paint);
    }
  }

  @override
  bool shouldRepaint(_CornersPainter old) => old.color != color;
}

/// Face oval for the liveness check, with a progress arc around it.
class WmFaceFrame extends StatelessWidget {
  const WmFaceFrame({super.key, required this.child, required this.progress});

  final Widget child;

  /// 0 to 1.
  final double progress;

  @override
  Widget build(BuildContext context) {
    final c = context.wmColors;
    return AspectRatio(
      aspectRatio: 0.8,
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: progress),
        duration: WmMotion.of(context),
        curve: WmMotion.curve,
        builder: (context, value, _) => CustomPaint(
          foregroundPainter: _ArcPainter(
            progress: value,
            track: c.surfaceMuted,
            fill: c.primary,
          ),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: ClipOval(
              child: ColoredBox(color: c.surfaceMuted, child: child),
            ),
          ),
        ),
      ),
    );
  }
}

class _ArcPainter extends CustomPainter {
  _ArcPainter({
    required this.progress,
    required this.track,
    required this.fill,
  });

  final double progress;
  final Color track;
  final Color fill;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(3);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;
    canvas.drawOval(rect, paint..color = track);
    if (progress > 0) {
      canvas.drawArc(
        rect,
        -math.pi / 2,
        2 * math.pi * progress.clamp(0, 1),
        false,
        paint..color = fill,
      );
    }
  }

  @override
  bool shouldRepaint(_ArcPainter old) =>
      old.progress != progress || old.fill != fill || old.track != track;
}
