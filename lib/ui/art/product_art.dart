import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../data/models/product.dart';
import '../model/figure/figure.dart';

/// Drawn product art on the soft tint, used instead of photos.
///
/// Clothing reuses the model's garment templates (lib/ui/model/figure/), so
/// a product looks the same in its card and on the model. [view] gives the product page three
/// different gallery shots of the same item.
class ProductArt extends StatelessWidget {
  const ProductArt({
    super.key,
    required this.art,
    this.view = 0,
    this.radius = 12,
    this.semanticLabel,
  });

  final ProductArtSpec art;

  /// 0: front. 1: close-up detail. 2: angled.
  final int view;
  final double radius;

  /// Describes the picture for screen readers. Omit when the surrounding card
  /// already names the product.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final op = context.op;
    final picture = ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: ColoredBox(
        color: op.tint,
        child: SizedBox.expand(
          child: CustomPaint(
            painter: ProductArtPainter(
              art: art,
              view: view,
              floor: Color.lerp(op.tint, op.ink, 0.07)!,
            ),
          ),
        ),
      ),
    );
    if (semanticLabel == null) return ExcludeSemantics(child: picture);
    return Semantics(
      label: semanticLabel,
      image: true,
      excludeSemantics: true,
      child: picture,
    );
  }
}

class ProductArtPainter extends CustomPainter {
  ProductArtPainter({
    required this.art,
    required this.view,
    required this.floor,
  });

  final ProductArtSpec art;
  final int view;
  final Color floor;

  @override
  void paint(Canvas canvas, Size size) {
    final style = art.kind.garmentType;
    // Clothing is cropped from model space; objects are drawn in a 100 box.
    final Rect source = style != null
        ? garmentBounds(style)
        : const Rect.fromLTWH(0, 0, 100, 100);

    // Fit the source into the box with breathing room.
    final padding = style != null ? 0.12 : 0.16;
    final box = Rect.fromLTWH(
      size.width * padding,
      size.height * padding,
      size.width * (1 - padding * 2),
      size.height * (1 - padding * 2),
    );
    var scale = math.min(box.width / source.width, box.height / source.height);
    var focus = source.center;

    // Alternative gallery shots.
    double rotation = 0;
    if (view == 1) {
      scale *= 1.7;
      focus = Offset(source.center.dx, source.top + source.height * 0.32);
    } else if (view == 2) {
      scale *= 0.92;
      rotation = -0.12;
    }

    // Floor shadow for standing objects.
    if (style == null && view != 1) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(
            size.width / 2,
            box.center.dy + source.height * scale * 0.47,
          ),
          width: source.width * scale * 0.62,
          height: math.max(6, size.height * 0.035),
        ),
        Paint()..color = floor,
      );
    }

    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.rotate(rotation);
    canvas.scale(scale);
    canvas.translate(-focus.dx, -focus.dy);

    if (style != null) {
      paintGarment(canvas, style, art.colour);
    } else {
      _paintObject(canvas, art);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(ProductArtPainter old) =>
      old.art != art || old.view != view || old.floor != floor;
}

// ---------------------------------------------------------------------------
// Objects, drawn in a 100 × 100 box.
// ---------------------------------------------------------------------------

Color _darker(Color c, double t) => Color.lerp(c, const Color(0xFF000000), t)!;
Color _lighter(Color c, double t) => Color.lerp(c, const Color(0xFFFFFFFF), t)!;
bool _isDark(Color c) => c.computeLuminance() < 0.12;

Paint _fill(Color c) => Paint()..color = c;
Paint _stroke(Color c, double w) => Paint()
  ..color = c
  ..style = PaintingStyle.stroke
  ..strokeWidth = w
  ..strokeCap = StrokeCap.round;

void _rrect(
  Canvas canvas,
  Rect r,
  double radius,
  Color c, {
  bool outline = true,
}) {
  final rr = RRect.fromRectAndRadius(r, Radius.circular(radius));
  canvas.drawRRect(rr, _fill(c));
  // Flat shading on the right third.
  canvas.save();
  canvas.clipRRect(rr);
  canvas.drawRect(
    Rect.fromLTRB(r.left + r.width * 0.68, r.top, r.right, r.bottom),
    _fill(_darker(c, 0.07)),
  );
  canvas.restore();
  if (outline) {
    canvas.drawRRect(rr, _stroke(_darker(c, _isDark(c) ? 0.3 : 0.16), 0.6));
  }
}

void _paintObject(Canvas canvas, ProductArtSpec art) {
  final c = art.colour;
  final accent = art.accent ?? _darker(c, 0.3);
  switch (art.kind) {
    case ArtKind.handbag:
      // Handle.
      canvas.drawPath(
        Path()
          ..moveTo(34, 42)
          ..cubicTo(34, 14, 66, 14, 66, 42),
        _stroke(_darker(c, 0.12), 4),
      );
      _rrect(canvas, const Rect.fromLTWH(16, 38, 68, 50), 8, c);
      // Flap and clasp.
      final flap = Path()
        ..moveTo(16, 46)
        ..lineTo(84, 46)
        ..lineTo(84, 58)
        ..quadraticBezierTo(50, 72, 16, 58)
        ..close();
      canvas.drawPath(flap, _fill(_darker(c, 0.1)));
      canvas.drawCircle(const Offset(50, 63), 3.4, _fill(accent));
      canvas.drawCircle(
        const Offset(50, 63),
        3.4,
        _stroke(_darker(accent, 0.25), 0.6),
      );

    case ArtKind.watch:
      _rrect(canvas, const Rect.fromLTWH(40, 4, 20, 92), 6, c);
      // Strap holes.
      for (final y in <double>[76, 82, 88]) {
        canvas.drawCircle(Offset(50, y), 1.1, _fill(_darker(c, 0.35)));
      }
      canvas.drawRect(
        const Rect.fromLTWH(72, 46, 5, 8),
        _fill(accent),
      ); // crown
      canvas.drawCircle(const Offset(50, 50), 24, _fill(accent));
      canvas.drawCircle(
        const Offset(50, 50),
        24,
        _stroke(_darker(accent, 0.2), 0.8),
      );
      canvas.drawCircle(
        const Offset(50, 50),
        19.5,
        _fill(const Color(0xFFF7F5F0)),
      );
      for (var i = 0; i < 12; i++) {
        final a = i * math.pi / 6;
        final o = Offset(50 + math.sin(a) * 16.5, 50 - math.cos(a) * 16.5);
        canvas.drawCircle(
          o,
          i % 3 == 0 ? 1.1 : 0.6,
          _fill(const Color(0xFF3A3B3A)),
        );
      }
      final hand = _stroke(const Color(0xFF262626), 1.6);
      canvas.drawLine(const Offset(50, 50), const Offset(50, 37), hand);
      canvas.drawLine(const Offset(50, 50), const Offset(59, 54), hand);
      canvas.drawCircle(
        const Offset(50, 50),
        1.6,
        _fill(const Color(0xFF262626)),
      );

    case ArtKind.sunglasses:
      final frame = _darker(c, 0.05);
      canvas.drawLine(
        const Offset(4, 44),
        const Offset(14, 46),
        _stroke(frame, 3),
      );
      canvas.drawLine(
        const Offset(96, 44),
        const Offset(86, 46),
        _stroke(frame, 3),
      );
      for (final x in <double>[12, 54]) {
        final lens = RRect.fromRectAndRadius(
          Rect.fromLTWH(x, 38, 34, 28),
          const Radius.circular(13),
        );
        canvas.drawRRect(lens, _fill(frame));
        canvas.drawRRect(
          lens.deflate(3),
          _fill(Color.lerp(accent, const Color(0xFF1E1E1E), 0.35)!),
        );
        // Lens glint.
        canvas.drawLine(
          Offset(x + 9, 46),
          Offset(x + 15, 44),
          _stroke(const Color(0x55FFFFFF), 2),
        );
      }
      canvas.drawPath(
        Path()
          ..moveTo(46, 46)
          ..quadraticBezierTo(50, 40, 54, 46),
        _stroke(frame, 3),
      );

    case ArtKind.headphones:
      canvas.drawPath(
        Path()
          ..moveTo(24, 60)
          ..cubicTo(20, 12, 80, 12, 76, 60),
        _stroke(c, 7),
      );
      canvas.drawPath(
        Path()
          ..moveTo(24, 60)
          ..cubicTo(20, 12, 80, 12, 76, 60),
        _stroke(_darker(c, 0.2), 1),
      );
      for (final x in <double>[14, 68]) {
        _rrect(canvas, Rect.fromLTWH(x, 50, 18, 34), 9, c);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x == 14 ? x + 12 : x - 2, 54, 8, 26),
            const Radius.circular(4),
          ),
          _fill(accent),
        );
      }

    case ArtKind.phone:
      _rrect(canvas, const Rect.fromLTWH(29, 6, 42, 88), 9, c);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(32.5, 9.5, 35, 81),
          const Radius.circular(6.5),
        ),
        _fill(accent),
      );
      // Screen: a tiny abstract home screen.
      final tile = _fill(_lighter(accent, 0.14));
      for (var row = 0; row < 3; row++) {
        for (var col = 0; col < 3; col++) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(37 + col * 9.5, 24 + row * 10.0, 7, 7),
              const Radius.circular(2),
            ),
            tile,
          );
        }
      }
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(44, 12.5, 12, 3.5),
          const Radius.circular(2),
        ),
        _fill(const Color(0xFF111111)),
      );

    case ArtKind.perfume:
      _rrect(canvas, const Rect.fromLTWH(42, 26, 16, 12), 2, _lighter(c, 0.35));
      _rrect(canvas, const Rect.fromLTWH(37, 8, 26, 20), 4, accent);
      // Glass bottle with liquid.
      final bottle = RRect.fromRectAndRadius(
        const Rect.fromLTWH(24, 36, 52, 56),
        const Radius.circular(8),
      );
      canvas.drawRRect(bottle, _fill(_lighter(c, 0.55)));
      canvas.save();
      canvas.clipRRect(bottle);
      canvas.drawRect(const Rect.fromLTWH(24, 50, 52, 42), _fill(c));
      canvas.drawRect(
        const Rect.fromLTWH(60, 36, 16, 56),
        _fill(const Color(0x14000000)),
      );
      canvas.restore();
      canvas.drawRRect(bottle, _stroke(_darker(c, 0.2), 0.7));
      canvas.drawRect(
        const Rect.fromLTWH(34, 62, 32, 16),
        _fill(const Color(0xFFF7F5F0)),
      );
      canvas.drawLine(
        const Offset(39, 68),
        const Offset(61, 68),
        _stroke(const Color(0xFF3A3B3A), 1),
      );
      canvas.drawLine(
        const Offset(43, 72.5),
        const Offset(57, 72.5),
        _stroke(const Color(0xFF8A857C), 0.8),
      );

    case ArtKind.serum:
      // Dropper bulb and collar.
      _rrect(canvas, const Rect.fromLTWH(42, 4, 16, 24), 8, accent);
      _rrect(
        canvas,
        const Rect.fromLTWH(39, 26, 22, 10),
        2,
        _lighter(accent, 0.1),
      );
      _rrect(canvas, const Rect.fromLTWH(30, 34, 40, 60), 10, c);
      canvas.drawRect(
        const Rect.fromLTWH(36, 56, 28, 22),
        _fill(const Color(0xFFF7F5F0)),
      );
      canvas.drawLine(
        const Offset(40, 62),
        const Offset(60, 62),
        _stroke(const Color(0xFF3A3B3A), 1),
      );
      canvas.drawLine(
        const Offset(43, 67),
        const Offset(57, 67),
        _stroke(const Color(0xFF8A857C), 0.8),
      );
      canvas.drawLine(
        const Offset(36, 42),
        const Offset(36, 52),
        _stroke(const Color(0x40FFFFFF), 2.4),
      );

    case ArtKind.candle:
      _rrect(canvas, const Rect.fromLTWH(22, 38, 56, 54), 12, c);
      canvas.drawOval(const Rect.fromLTWH(26, 34, 48, 12), _fill(accent));
      canvas.drawOval(
        const Rect.fromLTWH(26, 34, 48, 12),
        _stroke(_darker(accent, 0.12), 0.6),
      );
      canvas.drawLine(
        const Offset(50, 40),
        const Offset(50, 31),
        _stroke(const Color(0xFF3A3B3A), 1.3),
      );
      // Flame.
      canvas.drawPath(
        Path()
          ..moveTo(50, 14)
          ..quadraticBezierTo(57, 24, 50, 31)
          ..quadraticBezierTo(43, 24, 50, 14)
          ..close(),
        _fill(const Color(0xFFE7A23C)),
      );
      // Label band.
      canvas.drawRect(
        const Rect.fromLTWH(34, 60, 32, 12),
        _fill(_lighter(c, 0.4)),
      );

    case ArtKind.mug:
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(62, 42, 24, 28),
          const Radius.circular(12),
        ),
        _stroke(_darker(c, 0.06), 6),
      );
      _rrect(canvas, const Rect.fromLTWH(18, 30, 50, 60), 10, c);
      canvas.drawOval(
        const Rect.fromLTWH(20, 27, 46, 9),
        _fill(_darker(c, 0.25)),
      );
      // Glaze line and speckles.
      canvas.drawLine(
        const Offset(19, 48),
        const Offset(67, 48),
        _stroke(_lighter(c, 0.2), 1),
      );
      final speck = _fill(_darker(c, 0.3));
      for (final p in const [
        Offset(28, 58),
        Offset(40, 70),
        Offset(52, 56),
        Offset(34, 80),
        Offset(58, 76),
        Offset(46, 62),
      ]) {
        canvas.drawCircle(p, 0.9, speck);
      }

    case ArtKind.lamp:
      // Base, stem, shade.
      canvas.drawOval(const Rect.fromLTWH(30, 86, 40, 9), _fill(accent));
      canvas.drawRect(const Rect.fromLTWH(48.5, 46, 3, 42), _fill(accent));
      final shade = Path()
        ..moveTo(32, 12)
        ..lineTo(68, 12)
        ..lineTo(80, 50)
        ..lineTo(20, 50)
        ..close();
      canvas.drawPath(shade, _fill(c));
      canvas.save();
      canvas.clipPath(shade);
      canvas.drawRect(
        const Rect.fromLTWH(60, 12, 30, 40),
        _fill(_darker(c, 0.07)),
      );
      // Pleats.
      for (var i = 0; i <= 6; i++) {
        final t = i / 6;
        canvas.drawLine(
          Offset(32 + 36 * t, 12),
          Offset(20 + 60 * t, 50),
          _stroke(_darker(c, 0.12), 0.6),
        );
      }
      canvas.restore();
      canvas.drawPath(shade, _stroke(_darker(c, _isDark(c) ? 0.3 : 0.16), 0.7));

    case ArtKind.cap:
      final crown = Path()
        ..moveTo(18, 64)
        ..cubicTo(18, 22, 82, 22, 82, 64)
        ..close();
      canvas.drawPath(crown, _fill(c));
      // Panel seams and the button on top.
      final seam = _stroke(_darker(c, 0.18), 0.8);
      canvas.drawLine(const Offset(50, 33), const Offset(50, 64), seam);
      canvas.drawPath(
        Path()
          ..moveTo(50, 33)
          ..quadraticBezierTo(34, 40, 32, 64),
        seam,
      );
      canvas.drawCircle(const Offset(50, 32), 2.4, _fill(_darker(c, 0.2)));
      // Brim.
      final brim = Path()
        ..moveTo(14, 64)
        ..lineTo(86, 64)
        ..quadraticBezierTo(98, 66, 94, 74)
        ..quadraticBezierTo(60, 80, 14, 70)
        ..close();
      canvas.drawPath(brim, _fill(_darker(c, 0.12)));
      canvas.drawPath(crown, _stroke(_darker(c, _isDark(c) ? 0.3 : 0.16), 0.6));
      // Small logo patch.
      _rrect(canvas, const Rect.fromLTWH(56, 46, 12, 7), 1.5, accent);

    case ArtKind.sandals:
      // A pair seen from above: sole, toe strap and cross strap.
      for (final dx in <double>[0, 34]) {
        final sole = Rect.fromLTWH(18 + dx, 10, 30, 82);
        canvas.drawRRect(
          RRect.fromRectAndRadius(sole, const Radius.circular(15)),
          _fill(_darker(c, 0.22)),
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(sole.deflate(2.5), const Radius.circular(13)),
          _fill(_lighter(c, 0.1)),
        );
        final strap = _stroke(c, 6);
        canvas.drawLine(Offset(21 + dx, 40), Offset(45 + dx, 32), strap);
        canvas.drawLine(Offset(21 + dx, 52), Offset(45 + dx, 52), strap);
        canvas.drawCircle(Offset(33 + dx, 36), 2.2, _fill(accent));
      }

    case ArtKind.heels:
      // A pump seen from the side: heel, sole and a pointed toe.
      final heel = Path()
        ..moveTo(70, 50)
        ..lineTo(80, 50)
        ..lineTo(77, 90)
        ..lineTo(73, 90)
        ..close();
      canvas.drawPath(heel, _fill(_darker(c, 0.18)));
      final shoe = Path()
        ..moveTo(82, 34)
        ..quadraticBezierTo(84, 48, 80, 54)
        ..quadraticBezierTo(56, 60, 40, 76)
        ..quadraticBezierTo(26, 88, 10, 84)
        ..quadraticBezierTo(8, 76, 18, 72)
        ..quadraticBezierTo(42, 62, 56, 46)
        ..quadraticBezierTo(70, 34, 82, 34)
        ..close();
      canvas.drawPath(shoe, _fill(c));
      // Opening of the shoe.
      canvas.drawPath(
        Path()
          ..moveTo(80, 36)
          ..quadraticBezierTo(66, 40, 56, 50),
        _stroke(_darker(c, 0.3), 2.2),
      );
      // Sole line.
      canvas.drawPath(
        Path()
          ..moveTo(80, 54)
          ..quadraticBezierTo(56, 60, 40, 76)
          ..quadraticBezierTo(26, 88, 10, 84),
        _stroke(accent, 1.6),
      );
      canvas.drawPath(shoe, _stroke(_darker(c, _isDark(c) ? 0.3 : 0.16), 0.6));

    case ArtKind.scarf:
      // A folded scarf: a soft square with a draped tail and fringe.
      _rrect(canvas, const Rect.fromLTWH(16, 18, 60, 44), 6, c);
      final tail = Path()
        ..moveTo(40, 58)
        ..quadraticBezierTo(46, 78, 38, 92)
        ..lineTo(62, 92)
        ..quadraticBezierTo(70, 76, 66, 58)
        ..close();
      canvas.drawPath(tail, _fill(_darker(c, 0.08)));
      // Folds.
      final fold = _stroke(_darker(c, 0.14), 0.8);
      for (final y in <double>[30, 42, 52]) {
        canvas.drawLine(Offset(20, y), Offset(72, y - 2), fold);
      }
      // Border stripe in the accent colour.
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(20, 22, 52, 36),
          const Radius.circular(4),
        ),
        _stroke(accent, 1.2),
      );
      final fringe = _stroke(_darker(c, 0.2), 0.9);
      for (var x = 40.0; x <= 62; x += 3) {
        canvas.drawLine(Offset(x, 92), Offset(x, 97), fringe);
      }

    case ArtKind.jewellery:
      // A fine chain necklace with a drop pendant.
      canvas.drawPath(
        Path()
          ..moveTo(18, 14)
          ..cubicTo(18, 64, 82, 64, 82, 14),
        _stroke(c, 2),
      );
      canvas.drawPath(
        Path()
          ..moveTo(26, 14)
          ..cubicTo(26, 80, 74, 80, 74, 14),
        _stroke(_darker(c, 0.1), 1.4),
      );
      // Beads along the outer chain.
      for (var i = 1; i < 8; i++) {
        final t = i / 8;
        final mt = 1 - t;
        final x =
            mt * mt * mt * 26 +
            3 * mt * mt * t * 26 +
            3 * mt * t * t * 74 +
            t * t * t * 74;
        final y =
            mt * mt * mt * 14 +
            3 * mt * mt * t * 80 +
            3 * mt * t * t * 80 +
            t * t * t * 14;
        canvas.drawCircle(Offset(x, y), 1.6, _fill(_lighter(c, 0.2)));
      }
      // Pendant.
      final drop = Path()
        ..moveTo(50, 64)
        ..quadraticBezierTo(60, 78, 50, 88)
        ..quadraticBezierTo(40, 78, 50, 64)
        ..close();
      canvas.drawPath(drop, _fill(accent));
      canvas.drawPath(drop, _stroke(_darker(c, 0.2), 1.2));
      canvas.drawCircle(const Offset(50, 64), 2.4, _fill(c));

    case ArtKind.headband:
      // A padded headband, seen from the front.
      canvas.drawPath(
        Path()
          ..moveTo(18, 80)
          ..cubicTo(10, 14, 90, 14, 82, 80),
        _stroke(_darker(c, 0.15), 13),
      );
      canvas.drawPath(
        Path()
          ..moveTo(18, 80)
          ..cubicTo(10, 14, 90, 14, 82, 80),
        _stroke(c, 10),
      );
      // A row of pearls or studs across the crown.
      for (var i = 0; i < 7; i++) {
        final a = math.pi * (0.22 + i * 0.093);
        final o = Offset(50 - math.cos(a) * 33, 52 - math.sin(a) * 26);
        canvas.drawCircle(o, 2.4, _fill(accent));
        canvas.drawCircle(o, 2.4, _stroke(_darker(accent, 0.2), 0.5));
      }

    case ArtKind.makeup:
      // A lipstick next to a round compact.
      _rrect(canvas, const Rect.fromLTWH(20, 50, 22, 42), 3, accent);
      _rrect(
        canvas,
        const Rect.fromLTWH(23, 34, 16, 18),
        2,
        _lighter(accent, 0.2),
      );
      final bullet = Path()
        ..moveTo(24, 36)
        ..lineTo(24, 22)
        ..quadraticBezierTo(30, 10, 38, 14)
        ..lineTo(38, 36)
        ..close();
      canvas.drawPath(bullet, _fill(c));
      canvas.drawPath(bullet, _stroke(_darker(c, 0.25), 0.6));
      // Compact: lid, mirror and powder.
      canvas.drawCircle(const Offset(66, 70), 24, _fill(accent));
      canvas.drawCircle(
        const Offset(66, 70),
        24,
        _stroke(_darker(accent, 0.2), 0.8),
      );
      canvas.drawCircle(const Offset(66, 70), 19, _fill(_lighter(c, 0.35)));
      canvas.drawCircle(
        const Offset(66, 70),
        19,
        _stroke(_darker(c, 0.1), 0.6),
      );
      canvas.drawLine(
        const Offset(56, 62),
        const Offset(62, 58),
        _stroke(const Color(0x66FFFFFF), 2),
      );

    case ArtKind.speaker:
      // A rounded cylinder seen from the front: fabric grille, two drivers.
      _rrect(canvas, const Rect.fromLTWH(26, 14, 48, 76), 20, c);
      final grille = _stroke(_darker(c, 0.14), 0.7);
      for (var y = 24.0; y <= 80; y += 4) {
        canvas.drawLine(Offset(31, y), Offset(69, y), grille);
      }
      for (final (cy, r) in const [(36.0, 11.0), (66.0, 15.0)]) {
        canvas.drawCircle(Offset(50, cy), r, _fill(_darker(c, 0.22)));
        canvas.drawCircle(Offset(50, cy), r * 0.42, _fill(accent));
      }
      // Strap on top.
      canvas.drawLine(
        const Offset(42, 12),
        const Offset(58, 12),
        _stroke(_darker(c, 0.3), 3),
      );

    case ArtKind.pillow:
      // A plump pillow resting on folded bedding.
      _rrect(canvas, const Rect.fromLTWH(10, 62, 80, 26), 6, _darker(c, 0.06));
      canvas.drawLine(
        const Offset(12, 75),
        const Offset(88, 75),
        _stroke(_darker(c, 0.16), 0.8),
      );
      final pillow = Path()
        ..moveTo(16, 30)
        ..quadraticBezierTo(50, 22, 84, 30)
        ..quadraticBezierTo(90, 46, 84, 62)
        ..quadraticBezierTo(50, 70, 16, 62)
        ..quadraticBezierTo(10, 46, 16, 30)
        ..close();
      canvas.drawPath(pillow, _fill(c));
      canvas.drawPath(
        pillow,
        _stroke(_darker(c, _isDark(c) ? 0.3 : 0.16), 0.8),
      );
      canvas.drawLine(
        const Offset(26, 46),
        const Offset(74, 46),
        _stroke(_darker(c, 0.08), 0.8),
      );

    case ArtKind.basket:
      // A woven basket with rope handles.
      final body = Path()
        ..moveTo(16, 38)
        ..lineTo(84, 38)
        ..lineTo(76, 88)
        ..lineTo(24, 88)
        ..close();
      canvas.drawPath(body, _fill(c));
      canvas.save();
      canvas.clipPath(body);
      final weave = _stroke(_darker(c, 0.16), 1);
      for (var y = 44.0; y < 88; y += 6) {
        canvas.drawLine(Offset(10, y), Offset(90, y), weave);
      }
      for (var x = 22.0; x < 84; x += 8) {
        canvas.drawLine(Offset(x, 38), Offset(x + 2, 88), weave);
      }
      canvas.restore();
      canvas.drawPath(body, _stroke(_darker(c, 0.2), 0.8));
      _rrect(canvas, const Rect.fromLTWH(13, 34, 74, 7), 3, _darker(c, 0.1));
      for (final x in const [22.0, 78.0]) {
        canvas.drawArc(
          Rect.fromCenter(center: Offset(x, 46), width: 9, height: 9),
          math.pi,
          math.pi,
          false,
          _stroke(accent, 2.2),
        );
      }

    case ArtKind.wallet:
      // A bifold wallet, slightly open, with cards peeking out.
      _rrect(
        canvas,
        const Rect.fromLTWH(26, 28, 44, 10),
        2,
        const Color(0xFFE7E3DA),
      );
      _rrect(
        canvas,
        const Rect.fromLTWH(30, 24, 40, 10),
        2,
        _lighter(accent, 0.2),
      );
      _rrect(canvas, const Rect.fromLTWH(16, 34, 68, 46), 7, c);
      canvas.drawLine(
        const Offset(20, 40),
        const Offset(80, 40),
        _stroke(_darker(c, 0.2), 0.8),
      );
      // Stitching.
      final stitch = _stroke(_lighter(c, 0.3), 0.7);
      for (var x = 22.0; x < 80; x += 4) {
        canvas.drawLine(Offset(x, 75), Offset(x + 2, 75), stitch);
      }
      canvas.drawCircle(const Offset(76, 57), 2.4, _fill(accent));

    // Garments are drawn by paintGarment.
    case ArtKind.shirt ||
        ArtKind.tee ||
        ArtKind.knit ||
        ArtKind.dress ||
        ArtKind.robe ||
        ArtKind.trousers ||
        ArtKind.skirt ||
        ArtKind.shorts ||
        ArtKind.sneakers ||
        ArtKind.boots:
      break;
  }
}
