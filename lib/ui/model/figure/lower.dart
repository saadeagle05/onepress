part of 'figure.dart';

// ---------------------------------------------------------------------------
// Trousers, jeans, leggings, shorts
// ---------------------------------------------------------------------------

/// Where trousers sit: high on her waist, a little lower on him.
double riseY(Anatomy a) => a.waistY + (a.isMan ? 14 : 4);

/// Both legs of a pair of trousers as one shape.
///
/// [hipEase] and [thighEase]: room at the hip and thigh. Below the knee the
/// leg is [kneeHalf] wide each side of the leg's middle at the knee,
/// narrowing or widening to [hemHalf] at [hemY]. With [fitted], it follows
/// the calf instead, [fitEase] off the skin.
Path legwear(
  Anatomy a, {
  required double hemY,
  double? topY,
  double hipEase = 2.5,
  double thighEase = 4,
  double kneeHalf = 0,
  double hemHalf = 0,
  bool fitted = false,
  double fitEase = 1,
}) {
  final top = topY ?? riseY(a);
  final cr = a.crotchY;
  double natural(double y) => (a.legInnerX(y) - a.legOuterX(y)) / 2;
  double half(double y) {
    if (fitted) return natural(y) + fitEase;
    if (y <= a.kneeY) return kneeHalf;
    final f = ((y - a.kneeY) / (hemY - a.kneeY)).clamp(0.0, 1.0);
    // Never tighter than the calf underneath.
    return math.max(kneeHalf + (hemHalf - kneeHalf) * f, natural(y) + 1.5);
  }

  double outerAt(double y) => y <= a.kneeY && !fitted
      ? a.legOuterX(y) - thighEase
      : a.legMidX(y) - half(y);
  double innerAt(double y) => math.min(
    149.2,
    y <= a.kneeY && !fitted
        ? a.legInnerX(y) + thighEase
        : a.legMidX(y) + half(y),
  );

  final below = fitted
      ? [a.kneeY - 40, a.kneeY, a.kneeY + 30, a.kneeY + 62, a.kneeY + 110]
      : [cr + 60, a.kneeY, (a.kneeY + hemY) / 2];
  final pts = <V>[
    k(150, top + 1),
    k(a.torsoX(top) - hipEase * 0.6, top),
    v(a.legOuterX(a.hipY) - hipEase, a.hipY),
    v(a.legOuterX(cr + 14) - (fitted ? fitEase : thighEase), cr + 14),
    for (final y in below)
      if (y < hemY - 8) v(outerAt(y), y),
    k(outerAt(hemY), hemY),
    k(innerAt(hemY), hemY + 0.6),
    for (final y in below.reversed)
      if (y < hemY - 8) v(innerAt(y), y),
    v(
      math.min(
        149,
        a.legInnerX(cr + 30) + (fitted ? fitEase : thighEase * 0.8),
      ),
      cr + 30,
    ),
    k(150, cr + 5),
  ];
  return symShape(pts);
}

/// Stitching across each leg's hem, kept inside the legs.
void _hemSeam(
  Canvas canvas,
  Cloth c,
  Path legs,
  double y, {
  bool dashed = false,
}) {
  final b = legs.getBounds();
  canvas.save();
  canvas.clipPath(legs.shift(const Offset(0, -1.5)));
  seam(canvas, c, curve([v(b.left, y), v(b.right, y)]), dashed: dashed);
  canvas.restore();
}

/// Shading bands for both legs.
List<Rect> legBands(Anatomy a, double top, double hemY, double ease) => [
  Rect.fromLTRB(a.legOuterX(a.hipY) - ease - 2, top, 150, hemY),
  Rect.fromLTRB(150, top, mx(a.legOuterX(a.hipY) - ease - 2), hemY),
];

/// A waistband with a seam, belt loops for jeans and trousers.
void waistband(
  Canvas canvas,
  Anatomy a,
  Cloth c,
  double top, {
  double h = 9,
  double ease = 1.5,
  bool loops = true,
  bool button = true,
}) {
  final band = symShape([
    k(150, top + 1),
    k(a.torsoX(top) - ease, top),
    k(a.torsoX(top + h) - ease - 0.4, top + h),
    k(150, top + h + 1),
  ]);
  paintCloth(canvas, band, c, shade: 0.6);
  seam(canvas, c, band, dashed: c.pattern == GarmentPattern.denim);
  if (loops) {
    for (final x in [a.torsoX(top) + 8, 132.0]) {
      for (final xx in [x, mx(x)]) {
        canvas.drawRect(
          Rect.fromLTWH(xx - 1.5, top - 1, 3, h + 3),
          fill(darker(c.colour, 0.1)),
        );
        canvas.drawRect(
          Rect.fromLTWH(xx - 1.5, top - 1, 3, h + 3),
          stroke(alpha(c.line, 0.6), 0.5),
        );
      }
    }
  }
  if (button) {
    final metal = c.pattern == GarmentPattern.denim
        ? const Color(0xFFB8925A)
        : darker(c.colour, 0.3);
    canvas.drawCircle(Offset(150, top + h / 2 + 0.5), 2.4, fill(metal));
    canvas.drawCircle(
      Offset(150, top + h / 2 + 0.5),
      2.4,
      stroke(outlineOf(metal), 0.6),
    );
  }
}

/// Fly and front pockets.
void flyAndPockets(
  Canvas canvas,
  Anatomy a,
  Cloth c,
  double top, {
  bool slant = false,
}) {
  final denim = c.pattern == GarmentPattern.denim;
  seam(
    canvas,
    c,
    curve([v(155, top + 10), v(156, top + 40), v(150, a.crotchY - 2)]),
    dashed: denim,
  );
  canvas.drawPath(
    curve([v(150, top + 10), v(150, a.crotchY - 2)]),
    stroke(alpha(c.line, 0.6), 0.8),
  );
  for (final flip in [false, true]) {
    final y = top + 9;
    final x0 = a.torsoX(y) + 2;
    final pocket = slant
        ? curve([v(x0 + 14, y + 1), v(x0 + 2, y + 34)])
        : curve([v(x0 + 20, y + 1), v(x0 + 16, y + 16), v(x0 + 2, y + 22)]);
    final p = flip ? mirror(pocket) : pocket;
    canvas.drawPath(p, stroke(alpha(c.line, 0.7), 0.9));
    seam(canvas, c, p.shift(Offset(flip ? -2 : 2, 1.5)), dashed: denim);
  }
}

/// Creases and folds down each leg; [stack] bunches them at the hem.
void legFolds(
  Canvas canvas,
  Anatomy a,
  Cloth c,
  double hemY, {
  bool crease = false,
  bool stack = false,
  double strength = 1,
}) {
  for (final flip in [false, true]) {
    double x(double v) => flip ? mx(v) : v;
    final mid = a.legMidX(a.kneeY);
    if (crease) {
      canvas.drawPath(
        curve([
          v(x(a.legMidX(a.crotchY)), a.crotchY - 10),
          v(x(mid), a.kneeY),
          v(x(a.legMidX(hemY)), hemY - 2),
        ]),
        stroke(alpha(c.seam, 0.6), 0.9),
      );
    }
    // Crotch and knee wrinkles.
    fold(canvas, c, [
      v(x(146), a.crotchY + 4),
      v(x(136), a.crotchY + 22),
      v(x(128), a.crotchY + 30),
    ], strength: strength);
    fold(canvas, c, [
      v(x(mid - 8), a.kneeY - 4),
      v(x(mid + 2), a.kneeY + 2),
      v(x(mid + 9), a.kneeY - 2),
    ], strength: 0.7 * strength);
    if (stack) {
      for (final dy in [14.0, 28.0]) {
        fold(canvas, c, [
          v(x(a.legMidX(hemY) - 9), hemY - dy),
          v(x(a.legMidX(hemY)), hemY - dy + 4),
          v(x(a.legMidX(hemY) + 8), hemY - dy - 1),
        ], strength: 0.7 * strength);
      }
    }
  }
}

void _jeans(Canvas canvas, Anatomy a, Cloth c, GarmentType type) {
  final top = riseY(a);
  final Path p;
  final double hem;
  switch (type) {
    case GarmentType.skinnyJeans:
      hem = a.ankleY - 2;
      p = legwear(
        a,
        hemY: hem,
        hipEase: 1.2,
        thighEase: 1.6,
        fitted: true,
        fitEase: 1.6,
      );
    case GarmentType.wideLegJeans:
      hem = a.soleY - 3;
      p = legwear(
        a,
        hemY: hem,
        hipEase: 2.5,
        thighEase: 7,
        kneeHalf: 22,
        hemHalf: 27,
      );
    default:
      hem = a.ankleY + 8;
      final kh = (a.legInnerX(a.kneeY) - a.legOuterX(a.kneeY)) / 2 + 5;
      p = legwear(
        a,
        hemY: hem,
        hipEase: 2.5,
        thighEase: 4.5,
        kneeHalf: kh,
        hemHalf: kh - 0.5,
      );
  }
  paintCloth(canvas, p, c, bands: legBands(a, top, hem, 6));
  legFolds(canvas, a, c, hem, stack: type == GarmentType.straightJeans);
  flyAndPockets(canvas, a, c, top);
  waistband(canvas, a, c, top);
  // Side seams and hem stitching.
  for (final flip in [false, true]) {
    final s = curve([
      v(a.legOuterX(a.hipY) + 1, a.hipY),
      v(
        a.legMidX(a.kneeY) - (a.legInnerX(a.kneeY) - a.legOuterX(a.kneeY)) / 2,
        a.kneeY,
      ),
    ]);
    canvas.drawPath(flip ? mirror(s) : s, stroke(alpha(c.line, 0.25), 0.7));
  }
  _hemSeam(canvas, c, p, hem - 4, dashed: true);
}

void _trousers(Canvas canvas, Anatomy a, Cloth c) {
  final top = riseY(a);
  final hem = a.ankleY + 6;
  final kh = (a.legInnerX(a.kneeY) - a.legOuterX(a.kneeY)) / 2 + 8;
  final p = legwear(
    a,
    hemY: hem,
    hipEase: 3,
    thighEase: 6.5,
    kneeHalf: kh,
    hemHalf: kh + 1,
  );
  paintCloth(canvas, p, c, bands: legBands(a, top, hem, 7));
  legFolds(canvas, a, c, hem, crease: true);
  flyAndPockets(canvas, a, c, top, slant: true);
  waistband(canvas, a, c, top, h: 8, button: false);
  // Pleats.
  for (final x in [136.0, mx(136)]) {
    canvas.drawPath(
      curve([v(x, top + 9), v(x - (x < 150 ? 1 : -1), top + 30)]),
      stroke(alpha(c.seam, 0.8), 0.9),
    );
  }
}

void _joggers(Canvas canvas, Anatomy a, Cloth c) {
  final top = riseY(a) - 2;
  final cuffTop = a.ankleY - 16;
  final hem = a.ankleY - 4;
  final kh = (a.legInnerX(a.kneeY) - a.legOuterX(a.kneeY)) / 2 + 7;
  final natural = (a.legInnerX(hem) - a.legOuterX(hem)) / 2;
  final p = legwear(
    a,
    hemY: hem,
    hipEase: 4,
    thighEase: 6.5,
    kneeHalf: kh,
    hemHalf: natural + 3.5,
  );
  paintCloth(canvas, p, c, bands: legBands(a, top, hem, 7));
  legFolds(canvas, a, c, hem);
  // Gathers above the cuffs.
  for (final flip in [false, true]) {
    double x(double v) => flip ? mx(v) : v;
    final m = a.legMidX(cuffTop);
    for (final dx in [-6.0, 0.0, 6.0]) {
      fold(canvas, c, [
        v(x(m + dx), cuffTop - 18),
        v(x(m + dx * 0.7), cuffTop),
      ], strength: 0.7);
    }
    final cuff = shape([
      k(x(m - natural - 3.5), cuffTop),
      k(x(m + natural + 3.5), cuffTop),
      k(x(a.legMidX(hem) + natural + 3.5), hem),
      k(x(a.legMidX(hem) - natural - 3.5), hem),
    ]);
    paintCloth(canvas, cuff, c.plain.tinted(c.rib), shade: 0.7);
    _ribLines(canvas, cuff, c);
  }
  // Elastic waist with a drawstring.
  final band = symShape([
    k(150, top + 1),
    k(a.torsoX(top) - 2.5, top),
    k(a.torsoX(top + 11) - 2.5, top + 11),
    k(150, top + 12),
  ]);
  paintCloth(canvas, band, c.plain.tinted(c.rib), shade: 0.6);
  _ribLines(canvas, band, c);
  final cord = isDark(c.colour)
      ? const Color(0xFFEDE9E1)
      : darker(c.colour, 0.35);
  for (final flip in [false, true]) {
    double x(double v) => flip ? mx(v) : v;
    canvas.drawPath(
      curve([v(x(148), top + 7), v(x(145), top + 24), v(x(146), top + 38)]),
      stroke(cord, 1.5),
    );
  }
  // Side pocket seams.
  for (final flip in [false, true]) {
    final s = curve([
      v(a.torsoX(top + 14) + 6, top + 14),
      v(a.legOuterX(a.hipY) + 3, a.hipY + 6),
    ]);
    seam(canvas, c, flip ? mirror(s) : s);
  }
}

void _leggings(Canvas canvas, Anatomy a, Cloth c) {
  final top = a.waistY - 4;
  final hem = a.ankleY - 6;
  final p = legwear(
    a,
    hemY: hem,
    topY: top,
    hipEase: 0.4,
    thighEase: 0.6,
    fitted: true,
    fitEase: 0.6,
  );
  paintCloth(canvas, p, c, bands: legBands(a, top, hem, 1));
  // High waistband.
  final band = symShape([
    k(150, top + 0.5),
    k(a.torsoX(top) - 0.6, top),
    k(a.torsoX(top + 16) - 0.6, top + 16),
    v(140, top + 19),
    k(150, top + 20),
  ]);
  canvas.drawPath(band, stroke(alpha(c.seam, 0.8), 0.9));
  for (final flip in [false, true]) {
    double x(double v) => flip ? mx(v) : v;
    // Seam down the front of the leg and a soft knee crease.
    canvas.drawPath(
      curve([
        v(x(a.legMidX(a.crotchY) - 3), a.crotchY + 6),
        v(x(a.legMidX(a.kneeY) - 1), a.kneeY),
        v(x(a.legMidX(hem)), hem - 2),
      ]),
      stroke(alpha(c.seam, 0.4), 0.7),
    );
    fold(canvas, c, [
      v(x(146), a.crotchY + 4),
      v(x(138), a.crotchY + 18),
    ], strength: 0.5);
  }
}

void _shorts(Canvas canvas, Anatomy a, Cloth c) {
  final top = riseY(a);
  final hem = a.crotchY + 60;
  final natural = (a.legInnerX(hem) - a.legOuterX(hem)) / 2;
  final p = legwear(
    a,
    hemY: hem,
    hipEase: 2.5,
    thighEase: 6,
    kneeHalf: natural + 6,
    hemHalf: natural + 6,
  );
  paintCloth(canvas, p, c, bands: legBands(a, top, hem, 6));
  flyAndPockets(canvas, a, c, top, slant: true);
  waistband(canvas, a, c, top, h: 8);
  _hemSeam(canvas, c, p, hem - 5, dashed: c.pattern == GarmentPattern.denim);
  for (final flip in [false, true]) {
    double x(double v) => flip ? mx(v) : v;
    fold(canvas, c, [
      v(x(146), a.crotchY + 4),
      v(x(134), a.crotchY + 22),
    ], strength: 0.8);
  }
}

// ---------------------------------------------------------------------------
// Skirts
// ---------------------------------------------------------------------------

Path skirtPath(
  Anatomy a, {
  required double hemY,
  double flare = 12,
  double? topY,
}) {
  final top = topY ?? riseY(a) - 2;
  double f(double y) => ((y - top) / (hemY - top)).clamp(0.0, 1.0);
  return symShape([
    k(150, top + 1),
    k(a.torsoX(top) - 1.5, top),
    v(a.legOuterX(a.hipY) - 3 - flare * f(a.hipY) * 0.6, a.hipY),
    if (a.crotchY + 30 < hemY - 10)
      v(
        a.legOuterX(a.crotchY + 30) - 3 - flare * f(a.crotchY + 30),
        a.crotchY + 30,
      ),
    if (a.kneeY < hemY - 10)
      v(a.legOuterX(a.kneeY) - 3 - flare * f(a.kneeY), a.kneeY),
    k(a.legOuterX(hemY) - 3 - flare, hemY),
    v(130, hemY + 2.5),
    k(150, hemY + 3),
  ]);
}

void _skirt(Canvas canvas, Anatomy a, Cloth c, GarmentType type) {
  final top = riseY(a) - 2;
  final (hem, flare) = switch (type) {
    GarmentType.miniSkirt => (a.crotchY + 40, 14.0),
    GarmentType.pleatedSkirt => (a.kneeY - 10, 26.0),
    _ => (a.kneeY + 80, 18.0),
  };
  final p = skirtPath(a, hemY: hem, flare: flare);
  paintCloth(
    canvas,
    p,
    c,
    bands: [
      Rect.fromLTRB(a.legOuterX(hem) - flare - 3, top, 150, hem),
      Rect.fromLTRB(150, top, mx(a.legOuterX(hem) - flare - 3), hem),
    ],
  );
  if (type == GarmentType.pleatedSkirt) {
    // Knife pleats fanning out from the waistband.
    final hemL = a.legOuterX(hem) - 3 - flare;
    final topL = a.torsoX(top + 10);
    for (var i = 1; i < 10; i++) {
      final f = i / 10;
      final x0 = topL + (mx(topL) - topL) * f;
      final x1 = hemL + (mx(hemL) - hemL) * f;
      final l = curve([v(x0, top + 11), v(x1, hem + 2.5)]);
      canvas.drawPath(l, stroke(alpha(shadowInk, 0.28), 1.1));
      canvas.drawPath(
        l.shift(const Offset(1.5, 0)),
        stroke(alpha(const Color(0xFFFFFFFF), 0.12), 1),
      );
    }
  } else {
    _skirtFolds(
      canvas,
      a,
      c,
      hem,
      flare,
      count: type == GarmentType.miniSkirt ? 1 : 2,
    );
  }
  waistband(canvas, a, c, top, h: 8, loops: false, button: false);
}

// ---------------------------------------------------------------------------
// Shoes (left; mirrored for the right)
// ---------------------------------------------------------------------------

void _shoes(Canvas canvas, Anatomy a, Cloth c, GarmentType type, Color skin) {
  for (final flip in [false, true]) {
    canvas.save();
    if (flip) {
      canvas.translate(300, 0);
      canvas.scale(-1, 1);
    }
    switch (type) {
      case GarmentType.sneakers:
        _sneaker(canvas, a, c);
      case GarmentType.heels:
        _heel(canvas, a, c);
      case GarmentType.boots:
        _boot(canvas, a, c);
      case GarmentType.loafers:
        _loafer(canvas, a, c);
      case GarmentType.sandals || GarmentType.heeledSandals:
        _sandal(canvas, a, c, skin);
      default:
        break;
    }
    canvas.restore();
  }
}

/// The foot's outline points, for building shoes around it.
({double ox, double ix, double top, double sole, double toeX, double w}) _foot(
  Anatomy a,
) {
  final f = a.foot;
  final xs = f.map((p) => p.x);
  return (
    ox: f.first.x,
    ix: f.last.x,
    top: a.ankleY,
    sole: a.soleY,
    toeX: (xs.reduce(math.min) + xs.reduce(math.max)) / 2,
    w: xs.reduce(math.max) - xs.reduce(math.min),
  );
}

void _sneaker(Canvas canvas, Anatomy a, Cloth c) {
  final f = _foot(a);
  final s = f.sole;
  final upper = shape([
    k(f.ox - 2, f.top - 3),
    v(f.ix + 2, f.top - 4),
    v(f.ix + 6, s - 18),
    v(f.ix + 6.5, s - 6),
    v(f.toeX + 2, s - 1),
    v(f.ox - 9, s - 5),
    v(f.ox - 8, s - 16),
  ]);
  paintCloth(canvas, upper, c, shade: 0.8);
  // Tongue and laces.
  final tongue = shape([
    k(f.ox + 3, f.top - 6),
    k(f.ix - 2, f.top - 7),
    v(f.ix - 1, f.top + 16),
    v(f.toeX + 1, f.top + 20),
    v(f.ox + 3, f.top + 16),
  ]);
  paintCloth(canvas, tongue, c, shade: 0.4);
  final lace = isLight(c.colour)
      ? const Color(0xFFF2F0EA)
      : lighter(c.colour, 0.75);
  for (var i = 0; i < 4; i++) {
    final y = f.top + 1 + i * 4.6;
    canvas.drawLine(
      Offset(f.ox + 3.5, y),
      Offset(f.ix - 2.5, y + 0.8),
      stroke(darker(lace, 0.25), 2.2),
    );
    canvas.drawLine(
      Offset(f.ox + 3.5, y),
      Offset(f.ix - 2.5, y + 0.8),
      stroke(lace, 1.4),
    );
  }
  // Toe cap seam and a side panel.
  seam(
    canvas,
    c,
    curve([v(f.ox - 6, s - 9), v(f.toeX, s - 13), v(f.ix + 5, s - 10)]),
  );
  // Sole.
  final soleColour = isLight(c.colour)
      ? const Color(0xFFF4F2EE)
      : const Color(0xFFEDEAE4);
  final sole = shape([
    k(f.ox - 9.5, s - 6),
    v(f.toeX, s - 1.5),
    k(f.ix + 7, s - 7),
    k(f.ix + 7.5, s - 2),
    v(f.toeX + 1, s + 4),
    k(f.ox - 10, s - 1),
  ]);
  canvas.drawPath(sole, fill(soleColour));
  canvas.drawPath(sole, fill(alpha(shadowInk, 0.06)));
  canvas.drawPath(sole, stroke(const Color(0xFF9A968F), 0.9));
}

void _heel(Canvas canvas, Anatomy a, Cloth c) {
  final f = _foot(a);
  final s = f.sole;
  // The heel, behind the foot.
  final heel = shape([
    k(f.ox - 1, s - 10),
    k(f.ox + 4, s - 10),
    k(f.ox + 2.6, s + 5),
    k(f.ox + 0.8, s + 5),
  ]);
  canvas.drawPath(heel, fill(darker(c.colour, 0.2)));
  canvas.drawPath(heel, stroke(c.line, 0.8));
  // The vamp over the toes, pointed.
  final vamp = shape([
    k(f.ox - 4.5, s - 18),
    v(f.toeX - 2, s - 21),
    k(f.ix + 4, s - 19),
    v(f.ix + 3.5, s - 6),
    k(f.toeX + 1, s + 6),
    v(f.ox - 5.5, s - 5),
  ]);
  paintCloth(canvas, vamp, c, sheen: 0.8, shade: 0.8);
  canvas.drawPath(
    curve([
      v(f.ox - 4, s - 17.5),
      v(f.toeX - 2, s - 20.5),
      v(f.ix + 3.5, s - 18.5),
    ]),
    stroke(darker(c.colour, 0.3), 1.2),
  );
}

void _boot(Canvas canvas, Anatomy a, Cloth c) {
  final f = _foot(a);
  final s = f.sole;
  final shaftTop = a.ankleY - 46;
  final natural = (a.legInnerX(shaftTop) - a.legOuterX(shaftTop)) / 2;
  final m = a.legMidX(shaftTop);
  final boot = shape([
    k(m - natural - 4, shaftTop),
    k(m + natural + 4, shaftTop),
    v(f.ix + 4.5, f.top - 8),
    v(f.ix + 6, s - 10),
    v(f.toeX + 2, s - 1),
    v(f.ox - 8, s - 6),
    v(f.ox - 6, s - 18),
    v(f.ox - 3, f.top - 10),
  ]);
  paintCloth(canvas, boot, c, sheen: 0.6, shade: 0.9);
  // Elastic side panel and pull tab.
  final panel = shape([
    k(m - natural - 2, shaftTop + 2),
    k(m - natural + 6, shaftTop + 2),
    v(f.ox + 5, f.top - 6),
    k(f.ox + 1, f.top - 2),
    v(f.ox - 2, f.top - 14),
  ]);
  canvas.drawPath(panel, fill(alpha(darker(c.colour, 0.3), 0.7)));
  canvas.drawRect(
    Rect.fromLTWH(m - 3, shaftTop - 6, 6, 8),
    fill(darker(c.colour, 0.15)),
  );
  canvas.drawRect(
    Rect.fromLTWH(m - 3, shaftTop - 6, 6, 8),
    stroke(c.line, 0.7),
  );
  // Sole and heel.
  final sole = shape([
    k(f.ox - 8.5, s - 5),
    v(f.toeX, s - 0.5),
    k(f.ix + 6.5, s - 8),
    k(f.ix + 7, s - 3),
    v(f.toeX + 1, s + 3.5),
    k(f.ox - 9, s - 1),
  ]);
  canvas.drawPath(sole, fill(const Color(0xFF2A2522)));
  seam(
    canvas,
    c,
    curve([v(f.ox - 7, s - 7), v(f.toeX, s - 3), v(f.ix + 6, s - 9)]),
  );
}

void _loafer(Canvas canvas, Anatomy a, Cloth c) {
  final f = _foot(a);
  final s = f.sole;
  final shoe = shape([
    k(f.ox - 4, f.top + 10),
    v(f.toeX, f.top + 7),
    k(f.ix + 4, f.top + 9),
    v(f.ix + 6, s - 8),
    v(f.toeX + 1.5, s),
    v(f.ox - 8.5, s - 5),
    v(f.ox - 7, s - 15),
  ]);
  paintCloth(canvas, shoe, c, sheen: 0.8, shade: 0.9);
  // The saddle strap with its slit.
  final strap = shape([
    k(f.ox - 3.5, f.top + 15),
    v(f.toeX, f.top + 13),
    k(f.ix + 4.5, f.top + 15),
    k(f.ix + 4.8, f.top + 20),
    v(f.toeX, f.top + 18.5),
    k(f.ox - 4, f.top + 20.5),
  ]);
  paintCloth(canvas, strap, c.tinted(darker(c.colour, 0.12)), shade: 0.4);
  canvas.drawRRect(
    RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(f.toeX, f.top + 16.5),
        width: 8,
        height: 2.4,
      ),
      const Radius.circular(1.2),
    ),
    fill(darker(c.colour, 0.45)),
  );
  seam(
    canvas,
    c,
    curve([
      v(f.ox - 5, f.top + 24),
      v(f.toeX, s - 10),
      v(f.ix + 5, f.top + 24),
    ]),
  );
  final sole = shape([
    k(f.ox - 9, s - 5),
    v(f.toeX + 1, s),
    k(f.ix + 6.5, s - 8),
    k(f.ix + 6.8, s - 4),
    v(f.toeX + 1, s + 2.8),
    k(f.ox - 9.4, s - 2),
  ]);
  canvas.drawPath(sole, fill(const Color(0xFF3A2C24)));
}

void _sandal(Canvas canvas, Anatomy a, Cloth c, Color skin) {
  final f = _foot(a);
  final s = f.sole;
  // The sole, just showing round the foot.
  final sole = shape([
    k(f.ox - 7, s - 7),
    v(f.toeX, s + 2.5),
    k(f.ix + 6, s - 8),
    k(f.ix + 6, s - 4),
    v(f.toeX, s + 5),
    k(f.ox - 7.5, s - 3),
  ]);
  canvas.drawPath(sole, fill(mix(c.colour, const Color(0xFFC8A57E), 0.4)));
  canvas.drawPath(sole, stroke(c.line, 0.7));
  // Repaint the toes over the sole's front edge.
  final toes = shape([
    for (final p in a.foot.skip(3).take(5)) vo(p.o),
    v(f.toeX, s - 8),
  ]);
  canvas.drawPath(toes, fill(skin));
  canvas.drawPath(toes, fill(alpha(SkinTones(skin).shadow, 0.2)));
  // Straps across the foot and round the ankle.
  for (final (y, h) in [(s - 16.0, 5.5), (f.top + 2, 3.5)]) {
    final strap = shape([
      k(f.ox - 7, y),
      v(f.toeX, y - 1.5),
      k(f.ix + 5.5, y),
      k(f.ix + 5.5, y + h),
      v(f.toeX, y + h - 1.5),
      k(f.ox - 7, y + h),
    ]);
    canvas.drawPath(
      strap.shift(const Offset(0, 1.2)),
      fill(alpha(shadowInk, 0.2)),
    );
    paintCloth(canvas, strap, c, shade: 0.5);
  }
  canvas.drawPath(
    curve([v(f.toeX, f.top + 5), v(f.toeX - 0.5, s - 15)]),
    stroke(c.colour, 2.4),
  );
}
