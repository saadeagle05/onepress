part of 'figure.dart';

/// A garment's fabric: its colour and print.
class Cloth {
  const Cloth(this.colour, [this.pattern = GarmentPattern.plain]);

  final Color colour;
  final GarmentPattern pattern;

  Color get line => outlineOf(colour);

  /// Seams and details.
  Color get seam => detail(colour);

  /// The inside of the garment (linings, collars turned back).
  Color get inside =>
      isDark(colour) ? lighter(colour, 0.08) : darker(colour, 0.22);

  /// Rib knit bands (cuffs, hems, necklines).
  Color get rib =>
      isDark(colour) ? lighter(colour, 0.06) : darker(colour, 0.08);

  /// Topstitching: gold on denim, tone-on-tone otherwise.
  Color get stitch => pattern == GarmentPattern.denim
      ? const Color(0xFFD39A45)
      : alpha(seam, 0.7);

  Cloth tinted(Color c) => Cloth(c, pattern);
  Cloth get plain => Cloth(colour);
}

/// Paints [path] in [cloth]: colour, print, shading and outline.
///
/// [bands] are the rounded forms inside the shape (a torso, each sleeve,
/// each trouser leg); each is shaded on its own so the garment looks
/// rounded. Defaults to the whole shape. [sheen] adds the shine of leather
/// or satin.
void paintCloth(
  Canvas canvas,
  Path path,
  Cloth cloth, {
  List<Rect>? bands,
  double shade = 1,
  double sheen = 0,
  bool outline = true,
}) {
  final b = path.getBounds();
  canvas.drawPath(path, fill(cloth.colour));
  canvas.save();
  canvas.clipPath(path);
  _pattern(canvas, b, cloth);
  // Darker light on dark fabrics needs a stronger highlight to read.
  final s = shade * (isDark(cloth.colour) ? 1.35 : 1);
  for (final r in bands ?? [b]) {
    shadeAcross(canvas, r, strength: s);
    if (cloth.pattern == GarmentPattern.denim) _denimFade(canvas, r);
    if (sheen > 0) {
      canvas.drawRect(
        r,
        hGradient(
          r,
          [
            alpha(const Color(0xFFFFFFFF), 0),
            alpha(const Color(0xFFFFFFFF), 0.2 * sheen),
            alpha(const Color(0xFFFFFFFF), 0),
            alpha(const Color(0xFFFFFFFF), 0.08 * sheen),
            alpha(const Color(0xFFFFFFFF), 0),
          ],
          const [0.15, 0.3, 0.45, 0.72, 0.8],
        ),
      );
    }
  }
  // Light from above.
  canvas.drawRect(
    b,
    vGradient(
      b,
      [
        alpha(const Color(0xFFFFFFFF), 0.05),
        alpha(shadowInk, 0),
        alpha(shadowInk, 0.08),
      ],
      [0, 0.4, 1],
    ),
  );
  canvas.restore();
  if (outline) canvas.drawPath(path, stroke(cloth.line, 1.05));
}

/// A fold or crease: a soft shadow line with a highlight beside it.
void fold(Canvas canvas, Cloth cloth, List<V> pts, {double strength = 1}) {
  final p = curve(pts);
  canvas.drawPath(p, stroke(alpha(shadowInk, 0.2 * strength), 1.6));
  canvas.drawPath(
    p.shift(const Offset(1.4, 0)),
    stroke(alpha(const Color(0xFFFFFFFF), 0.1 * strength), 1.1),
  );
}

/// A seam line. Dashed topstitching when [dashed].
void seam(Canvas canvas, Cloth cloth, Path p, {bool dashed = false}) {
  if (!dashed) {
    canvas.drawPath(p, stroke(alpha(cloth.seam, 0.85), 0.8));
    return;
  }
  final dashes = Path();
  for (final m in p.computeMetrics()) {
    for (var d = 0.0; d < m.length; d += 3.6) {
      dashes.addPath(
        m.extractPath(d, math.min(d + 2.2, m.length)),
        Offset.zero,
      );
    }
  }
  canvas.drawPath(dashes, stroke(cloth.stitch, 0.75));
}

/// A button: a small disc with a highlight.
void button(Canvas canvas, Offset c, Color colour, {double r = 2}) {
  canvas.drawCircle(c, r, fill(colour));
  canvas.drawCircle(c, r, stroke(outlineOf(colour), 0.6));
  canvas.drawCircle(
    c.translate(-r * 0.3, -r * 0.3),
    r * 0.35,
    fill(alpha(const Color(0xFFFFFFFF), 0.5)),
  );
}

// ---------------------------------------------------------------------------
// Prints
// ---------------------------------------------------------------------------

/// The colour a print is drawn in on [c].
Color _printColour(Color c) => c.computeLuminance() > 0.42
    ? mix(darker(c, 0.55), const Color(0xFF243552), 0.55)
    : mix(c, const Color(0xFFFAF6EE), 0.82);

void _pattern(Canvas canvas, Rect b, Cloth cloth) {
  final c = cloth.colour;
  switch (cloth.pattern) {
    case GarmentPattern.plain:
      return;
    case GarmentPattern.stripes:
      final p = Path();
      for (var y = b.top + 3; y < b.bottom; y += 9) {
        p.addRect(Rect.fromLTWH(b.left, y, b.width, 3.4));
      }
      canvas.drawPath(p, fill(alpha(_printColour(c), 0.9)));
    case GarmentPattern.check:
      final darkBand = Path();
      final thin = Path();
      for (var x = b.left; x < b.right; x += 16) {
        darkBand.addRect(Rect.fromLTWH(x, b.top, 6, b.height));
        thin.addRect(Rect.fromLTWH(x + 11, b.top, 1, b.height));
      }
      for (var y = b.top; y < b.bottom; y += 16) {
        darkBand.addRect(Rect.fromLTWH(b.left, y, b.width, 6));
        thin.addRect(Rect.fromLTWH(b.left, y + 11, b.width, 1));
      }
      final dark = isDark(c) ? lighter(c, 0.35) : darker(c, 0.45);
      canvas.drawPath(darkBand, fill(alpha(dark, 0.38)));
      canvas.drawPath(
        thin,
        fill(alpha(isLight(c) ? darker(c, 0.5) : lighter(c, 0.6), 0.5)),
      );
    case GarmentPattern.floral:
      final petal = c.computeLuminance() > 0.42
          ? mix(c, const Color(0xFFB04A58), 0.6)
          : mix(c, const Color(0xFFF6E4DA), 0.75);
      final petal2 = c.computeLuminance() > 0.42
          ? mix(c, const Color(0xFF5E6FA8), 0.45)
          : mix(c, const Color(0xFFF2D27A), 0.6);
      final leaf = mix(c, const Color(0xFF4C6B47), 0.6);
      final centre = const Color(0xFFE2B85A);
      final petals = Path();
      final petals2 = Path();
      final leaves = Path();
      final centres = Path();
      var row = 0;
      for (var y = b.top - 6; y < b.bottom + 8; y += 15, row++) {
        var col = 0;
        for (
          var x = b.left - 6 + (row.isOdd ? 8 : 0);
          x < b.right + 8;
          x += 16, col++
        ) {
          final h = ((row * 73856093) ^ (col * 19349663)) & 0xFF;
          final o = Offset(x + (h % 5) - 2, y + ((h >> 3) % 5) - 2);
          final r = 1.9 + (h % 3) * 0.35;
          final rot = h / 40.0;
          final target = (h & 1) == 0 ? petals : petals2;
          for (var i = 0; i < 5; i++) {
            final a = rot + i * math.pi * 2 / 5;
            target.addOval(
              Rect.fromCircle(
                center: o + Offset(math.cos(a), math.sin(a)) * r * 1.15,
                radius: r,
              ),
            );
          }
          centres.addOval(Rect.fromCircle(center: o, radius: r * 0.6));
          final la = rot + 2.4;
          leaves.addOval(
            Rect.fromCenter(
              center: o + Offset(math.cos(la), math.sin(la)) * r * 3,
              width: r * 2.2,
              height: r * 1.1,
            ),
          );
        }
      }
      canvas.drawPath(leaves, fill(alpha(leaf, 0.75)));
      canvas.drawPath(petals, fill(petal));
      canvas.drawPath(petals2, fill(petal2));
      canvas.drawPath(centres, fill(centre));
    case GarmentPattern.denim:
      // Twill: fine diagonal lines, dark and light.
      final dark = Path();
      final light = Path();
      for (var x = b.left - b.height; x < b.right; x += 2.6) {
        dark
          ..moveTo(x, b.bottom)
          ..lineTo(x + b.height, b.top);
        light
          ..moveTo(x + 1.3, b.bottom)
          ..lineTo(x + 1.3 + b.height, b.top);
      }
      canvas.drawPath(dark, stroke(alpha(shadowInk, 0.12), 0.6));
      canvas.drawPath(light, stroke(alpha(const Color(0xFFFFFFFF), 0.07), 0.5));
  }
}

/// Worn-in fading down the middle of a denim panel.
void _denimFade(Canvas canvas, Rect r) {
  for (final (fy, h) in [(0.3, 0.32), (0.62, 0.18)]) {
    final c = Offset(r.left + r.width * 0.45, r.top + r.height * fy);
    canvas.drawOval(
      Rect.fromCenter(center: c, width: r.width * 0.55, height: r.height * h),
      Paint()
        ..shader = Gradient.radial(c, r.width * 0.3, [
          alpha(const Color(0xFFFFFFFF), 0.16),
          alpha(const Color(0xFFFFFFFF), 0),
        ]),
    );
  }
}
