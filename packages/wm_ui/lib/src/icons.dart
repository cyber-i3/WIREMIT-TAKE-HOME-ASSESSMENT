import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'tokens.dart';

/// Outline icons with a 1.5 px stroke (Material Icons are heavier).
enum WmIconGlyph {
  check,
  close,
  clock,
  minus,
  chevronLeft,
  chevronRight,
  eye,
  eyeOff,
  arrowUpRight,
  arrowDownLeft,
  phone,
  receipt,
  bag,
  card,
  settings,
  alert,
  refresh,
  lock,
  home,
  user,
  list,
  snowflake,
  gauge,
  camera,
  upload,
  image,
  bell,
}

class WmIcon extends StatelessWidget {
  const WmIcon(
    this.glyph, {
    super.key,
    this.color,
    this.size = WmSizes.icon,
    this.semanticLabel,
  });

  final WmIconGlyph glyph;
  final Color? color;
  final double size;

  /// null for decorative icons.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final resolved =
        color ?? IconTheme.of(context).color ?? const Color(0xFF000000);
    final icon = SizedBox.square(
      dimension: size,
      child: CustomPaint(painter: _WmIconPainter(glyph, resolved)),
    );
    if (semanticLabel == null) return ExcludeSemantics(child: icon);
    return Semantics(label: semanticLabel, image: true, child: icon);
  }
}

class _WmIconPainter extends CustomPainter {
  _WmIconPainter(this.glyph, this.color);

  final WmIconGlyph glyph;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    // Paths use a 24x24 grid. Keep the stroke at 1.5 after scaling.
    final scale = size.width / 24;
    canvas.scale(scale);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = WmSizes.iconStroke / scale
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    void line(double x1, double y1, double x2, double y2) =>
        canvas.drawLine(Offset(x1, y1), Offset(x2, y2), paint);
    void poly(List<Offset> points, {bool close = false}) {
      final path = Path()..addPolygon(points, close);
      canvas.drawPath(path, paint);
    }

    void rrect(double l, double t, double r, double b, double radius) => canvas
        .drawRRect(RRect.fromLTRBR(l, t, r, b, Radius.circular(radius)), paint);

    switch (glyph) {
      case WmIconGlyph.check:
        poly(const [Offset(5, 12.5), Offset(10, 17.5), Offset(19, 7)]);
      case WmIconGlyph.close:
        line(6, 6, 18, 18);
        line(18, 6, 6, 18);
      case WmIconGlyph.clock:
        canvas.drawCircle(const Offset(12, 12), 8.5, paint);
        poly(const [Offset(12, 7.5), Offset(12, 12), Offset(15, 14)]);
      case WmIconGlyph.minus:
        line(6, 12, 18, 12);
      case WmIconGlyph.chevronLeft:
        poly(const [Offset(15, 5), Offset(8, 12), Offset(15, 19)]);
      case WmIconGlyph.chevronRight:
        poly(const [Offset(9, 5), Offset(16, 12), Offset(9, 19)]);
      case WmIconGlyph.eye:
        _eyeOutline(canvas, paint);
        canvas.drawCircle(const Offset(12, 12), 3, paint);
      case WmIconGlyph.eyeOff:
        _eyeOutline(canvas, paint);
        canvas.drawCircle(const Offset(12, 12), 3, paint);
        line(4, 4, 20, 20);
      case WmIconGlyph.arrowUpRight:
        line(7, 17, 17, 7);
        poly(const [Offset(9, 7), Offset(17, 7), Offset(17, 15)]);
      case WmIconGlyph.arrowDownLeft:
        line(17, 7, 7, 17);
        poly(const [Offset(7, 9), Offset(7, 17), Offset(15, 17)]);
      case WmIconGlyph.phone:
        rrect(7, 3, 17, 21, 2.5);
        line(11, 18, 13, 18);
      case WmIconGlyph.receipt:
        poly(const [
          Offset(6, 3),
          Offset(18, 3),
          Offset(18, 21),
          Offset(15, 19),
          Offset(12, 21),
          Offset(9, 19),
          Offset(6, 21),
        ], close: true);
        line(9, 8, 15, 8);
        line(9, 12, 15, 12);
      case WmIconGlyph.bag:
        poly(const [
          Offset(5, 8),
          Offset(19, 8),
          Offset(18, 20.5),
          Offset(6, 20.5),
        ], close: true);
        final handle = Path()
          ..moveTo(9, 10)
          ..lineTo(9, 7)
          ..arcToPoint(const Offset(15, 7), radius: const Radius.circular(3))
          ..lineTo(15, 10);
        canvas.drawPath(handle, paint);
      case WmIconGlyph.card:
        rrect(3, 6, 21, 18, 2);
        line(3, 10, 21, 10);
        line(6.5, 14.5, 10, 14.5);
      case WmIconGlyph.settings:
        for (final (y, knobX) in const [
          (7.0, 9.0),
          (12.0, 15.0),
          (17.0, 7.0),
        ]) {
          line(4, y, knobX - 2, y);
          line(knobX + 2, y, 20, y);
          canvas.drawCircle(Offset(knobX, y), 2, paint);
        }
      case WmIconGlyph.alert:
        canvas.drawCircle(const Offset(12, 12), 8.5, paint);
        line(12, 7.5, 12, 12.5);
        line(12, 16, 12, 16.01);
      case WmIconGlyph.refresh:
        canvas.drawArc(
          Rect.fromCircle(center: const Offset(12, 12), radius: 7.5),
          -math.pi / 3,
          math.pi * 5 / 3,
          false,
          paint,
        );
        poly(const [Offset(16, 3.5), Offset(16, 7.5), Offset(20, 7.5)]);
      case WmIconGlyph.lock:
        rrect(5, 11, 19, 20.5, 2);
        final shackle = Path()
          ..moveTo(8, 11)
          ..lineTo(8, 8)
          ..arcToPoint(const Offset(16, 8), radius: const Radius.circular(4))
          ..lineTo(16, 11);
        canvas.drawPath(shackle, paint);
      case WmIconGlyph.home:
        poly(const [
          Offset(4, 10.5),
          Offset(12, 4),
          Offset(20, 10.5),
          Offset(20, 20),
          Offset(4, 20),
        ], close: true);
        poly(const [
          Offset(10, 20),
          Offset(10, 14),
          Offset(14, 14),
          Offset(14, 20),
        ]);
      case WmIconGlyph.user:
        canvas.drawCircle(const Offset(12, 8), 3.5, paint);
        final body = Path()
          ..moveTo(5, 20)
          ..quadraticBezierTo(5, 13.5, 12, 13.5)
          ..quadraticBezierTo(19, 13.5, 19, 20);
        canvas.drawPath(body, paint);
      case WmIconGlyph.list:
        for (final y in const [7.0, 12.0, 17.0]) {
          line(9, y, 20, y);
          line(4.5, y, 5, y);
        }
      case WmIconGlyph.snowflake:
        for (var i = 0; i < 3; i++) {
          final angle = i * math.pi / 3;
          final dx = 8.5 * math.cos(angle);
          final dy = 8.5 * math.sin(angle);
          line(12 - dx, 12 - dy, 12 + dx, 12 + dy);
        }
      case WmIconGlyph.gauge:
        canvas.drawArc(
          Rect.fromCircle(center: const Offset(12, 14), radius: 8),
          math.pi,
          math.pi,
          false,
          paint,
        );
        line(12, 14, 16, 9.5);
        line(4, 18, 20, 18);
      case WmIconGlyph.camera:
        poly(const [
          Offset(3, 8),
          Offset(7.5, 8),
          Offset(9, 5.5),
          Offset(15, 5.5),
          Offset(16.5, 8),
          Offset(21, 8),
          Offset(21, 19),
          Offset(3, 19),
        ], close: true);
        canvas.drawCircle(const Offset(12, 13), 3.5, paint);
      case WmIconGlyph.upload:
        line(12, 15, 12, 4);
        poly(const [Offset(7.5, 8.5), Offset(12, 4), Offset(16.5, 8.5)]);
        poly(const [
          Offset(4, 14),
          Offset(4, 20),
          Offset(20, 20),
          Offset(20, 14),
        ]);
      case WmIconGlyph.image:
        rrect(3.5, 4.5, 20.5, 19.5, 2);
        canvas.drawCircle(const Offset(9, 9.5), 1.5, paint);
        poly(const [
          Offset(3.5, 17),
          Offset(9, 12.5),
          Offset(13, 16),
          Offset(16, 13.5),
          Offset(20.5, 17),
        ]);
      case WmIconGlyph.bell:
        final bell = Path()
          ..moveTo(5.5, 17)
          ..lineTo(18.5, 17)
          ..quadraticBezierTo(17, 15, 17, 11)
          ..arcToPoint(
            const Offset(7, 11),
            radius: const Radius.circular(5),
            clockwise: false,
          )
          ..quadraticBezierTo(7, 15, 5.5, 17)
          ..close();
        canvas.drawPath(bell, paint);
        line(10.5, 20, 13.5, 20);
    }
  }

  void _eyeOutline(Canvas canvas, Paint paint) {
    final path = Path()
      ..moveTo(2.5, 12)
      ..quadraticBezierTo(12, 2, 21.5, 12)
      ..quadraticBezierTo(12, 22, 2.5, 12);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_WmIconPainter old) =>
      old.glyph != glyph || old.color != color;
}
