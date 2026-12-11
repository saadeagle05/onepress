import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Google's four-colour "G", for the "Continue with Google" button. Drawn
/// so it stays sharp at any size; decoration only (the button's label says
/// what it does).
class GoogleMark extends StatelessWidget {
  const GoogleMark({super.key, this.size = 20});

  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(size: Size.square(size), painter: _GooglePainter()),
  );
}

class _GooglePainter extends CustomPainter {
  static const _blue = Color(0xFF4285F4);
  static const _green = Color(0xFF34A853);
  static const _yellow = Color(0xFFFBBC05);
  static const _red = Color(0xFFEA4335);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final stroke = s * 0.2;
    final centre = Offset(size.width / 2, size.height / 2);
    final radius = (s - stroke) / 2;
    final ring = Rect.fromCircle(center: centre, radius: radius);
    double deg(double d) => d * math.pi / 180;

    Paint pen(Color c) => Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..isAntiAlias = true;

    // Angles run clockwise from three o'clock; the opening is top right.
    canvas
      ..drawArc(ring, deg(0), deg(45), false, pen(_blue))
      ..drawArc(ring, deg(45), deg(90), false, pen(_green))
      ..drawArc(ring, deg(135), deg(80), false, pen(_yellow))
      ..drawArc(ring, deg(215), deg(103), false, pen(_red))
      // The bar into the middle.
      ..drawRect(
        Rect.fromLTRB(
          centre.dx,
          centre.dy - stroke / 2,
          centre.dx + radius + stroke / 2,
          centre.dy + stroke / 2,
        ),
        Paint()..color = _blue,
      );
  }

  @override
  bool shouldRepaint(_GooglePainter oldDelegate) => false;
}
