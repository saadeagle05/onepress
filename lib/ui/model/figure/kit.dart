part of 'figure.dart';

// ---------------------------------------------------------------------------
// Points and smooth shapes
// ---------------------------------------------------------------------------

/// A point on a shape's outline. [corner] points get a sharp corner; the
/// rest are joined with smooth curves.
class V {
  const V(this.x, this.y, {this.corner = false});
  final double x;
  final double y;
  final bool corner;

  Offset get o => Offset(x, y);

  /// This point mirrored across the model's centre line.
  V get mirrored => V(mx(x), y, corner: corner);

  V shift(double dx, double dy) => V(x + dx, y + dy, corner: corner);
}

/// A smooth point.
V v(double x, double y) => V(x, y);

/// A corner point.
V k(double x, double y) => V(x, y, corner: true);

V vo(Offset o) => V(o.dx, o.dy);
V ko(Offset o) => V(o.dx, o.dy, corner: true);

/// [x] mirrored across the centre line.
double mx(double x) => FigureCanvas.centreX * 2 - x;

/// A closed shape through [pts]: Catmull-Rom curves, sharp at corners.
Path shape(List<V> pts) {
  final path = Path();
  final n = pts.length;
  if (n < 2) return path;
  path.moveTo(pts[0].x, pts[0].y);
  for (var i = 0; i < n; i++) {
    _segment(
      path,
      pts[(i - 1 + n) % n],
      pts[i],
      pts[(i + 1) % n],
      pts[(i + 2) % n],
    );
  }
  return path..close();
}

/// An open curve through [pts] (for folds, seams and strands).
Path curve(List<V> pts) {
  final path = Path();
  final n = pts.length;
  if (n < 2) return path;
  path.moveTo(pts[0].x, pts[0].y);
  for (var i = 0; i < n - 1; i++) {
    final p0 = i == 0 ? pts[0] : pts[i - 1];
    final p3 = i + 2 < n ? pts[i + 2] : pts[n - 1];
    _segment(
      path,
      p0,
      pts[i],
      pts[i + 1],
      p3,
      startCorner: i == 0,
      endCorner: i + 2 >= n,
    );
  }
  return path;
}

/// Curve [p1] → [p2]; [p0] and [p3] are its neighbours.
void _segment(
  Path path,
  V p0,
  V p1,
  V p2,
  V p3, {
  bool startCorner = false,
  bool endCorner = false,
}) {
  final a = p1.o;
  final b = p2.o;
  final t1 = (p1.corner || startCorner) ? (b - a) / 3 : (b - p0.o) / 6;
  final t2 = (p2.corner || endCorner) ? (b - a) / 3 : (p3.o - a) / 6;
  final c1 = a + t1;
  final c2 = b - t2;
  path.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, b.dx, b.dy);
}

/// A shape that is the same on both sides of the centre line. [half] runs
/// down the left side, from a point on the centre line at the top to one at
/// the bottom; the right side is its mirror image.
Path symShape(List<V> half) => shape([
  ...half,
  for (final p in half.reversed.skip(1).take(half.length - 2)) p.mirrored,
]);

final _mirrorMatrix = Float64List.fromList([
  -1, 0, 0, 0, //
  0, 1, 0, 0, //
  0, 0, 1, 0, //
  FigureCanvas.centreX * 2, 0, 0, 1,
]);

/// [path] mirrored across the centre line.
Path mirror(Path path) => path.transform(_mirrorMatrix);

/// Both [path] and its mirror image.
Path both(Path path) => Path()
  ..addPath(path, Offset.zero)
  ..addPath(mirror(path), Offset.zero);

Path union(Path a, Path b) => Path.combine(PathOperation.union, a, b);

Offset lerpO(Offset a, Offset b, double t) => Offset.lerp(a, b, t)!;

// ---------------------------------------------------------------------------
// Colours and paints
// ---------------------------------------------------------------------------

Color mix(Color a, Color b, double t) => Color.lerp(a, b, t)!;
Color darker(Color c, double t) => mix(c, const Color(0xFF000000), t);
Color lighter(Color c, double t) => mix(c, const Color(0xFFFFFFFF), t);
Color alpha(Color c, double a) => c.withValues(alpha: a);

bool isDark(Color c) => c.computeLuminance() < 0.1;
bool isLight(Color c) => c.computeLuminance() > 0.6;

/// Seam and detail colour that stays visible on light and dark fabrics.
Color detail(Color c) => isDark(c) ? lighter(c, 0.22) : darker(c, 0.22);

/// The outline colour for a fill.
Color outlineOf(Color c) =>
    isDark(c) ? mix(c, const Color(0xFF000000), 0.6) : darker(c, 0.5);

Paint fill(Color c) => Paint()
  ..color = c
  ..isAntiAlias = true;

Paint stroke(Color c, [double width = 1]) => Paint()
  ..color = c
  ..style = PaintingStyle.stroke
  ..strokeWidth = width
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round
  ..isAntiAlias = true;

/// Evenly spaced stops for [colours], unless [stops] are given.
List<double>? _stops(List<Color> colours, List<double>? stops) =>
    stops ??
    (colours.length == 2
        ? null
        : [for (var i = 0; i < colours.length; i++) i / (colours.length - 1)]);

/// A left-to-right gradient across [r].
Paint hGradient(Rect r, List<Color> colours, [List<double>? stops]) => Paint()
  ..shader = Gradient.linear(
    r.centerLeft,
    r.centerRight,
    colours,
    _stops(colours, stops),
  );

/// A top-to-bottom gradient across [r].
Paint vGradient(Rect r, List<Color> colours, [List<double>? stops]) => Paint()
  ..shader = Gradient.linear(
    r.topCenter,
    r.bottomCenter,
    colours,
    _stops(colours, stops),
  );

Paint radial(Offset c, double r, List<Color> colours, [List<double>? stops]) =>
    Paint()..shader = Gradient.radial(c, r, colours, _stops(colours, stops));

/// The warm shadow tone used on skin and fabric.
const shadowInk = Color(0xFF2A1A1E);

/// Light-from-the-front-left shading across a rounded form spanning [r]:
/// a soft shadow on both edges (deeper on the right), a highlight just left
/// of the middle. [strength] scales it.
void shadeAcross(Canvas canvas, Rect r, {double strength = 1}) {
  final s = strength;
  canvas.drawRect(
    r,
    hGradient(
      r,
      [
        alpha(shadowInk, 0.20 * s),
        alpha(shadowInk, 0),
        alpha(const Color(0xFFFFFFFF), 0.10 * s),
        alpha(const Color(0xFFFFFFFF), 0),
        alpha(shadowInk, 0.16 * s),
        alpha(shadowInk, 0.30 * s),
      ],
      const [0, 0.26, 0.42, 0.6, 0.86, 1],
    ),
  );
}

/// Draws [path] filled with [c] and outlined.
void fillOutline(Canvas canvas, Path path, Color c, {double width = 1}) {
  canvas
    ..drawPath(path, fill(c))
    ..drawPath(path, stroke(outlineOf(c), width));
}
