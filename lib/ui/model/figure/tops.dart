part of 'figure.dart';

// ---------------------------------------------------------------------------
// Building blocks
// ---------------------------------------------------------------------------

/// The front of a top or dress, both sides.
///
/// [neckFront]: how far below the base of the neck the neckline dips at the
/// centre. [neckWide]: how far out from the neck it starts. [ease]: room
/// around the body. [hemY]: where it ends. [flare]: extra width at the hem.
/// [hemDip]: how much lower the hem is at the centre.
Path topPanel(
  Anatomy a, {
  double neckFront = 12,
  double neckWide = 1.5,
  required double hemY,
  double ease = 4,
  double flare = 0,
  double hemDip = 2,
  double vNeck = 0,
  double waistIn = 0,
}) {
  final nb = a.neckBase;
  final nx = nb.dx - neckWide;
  final ny = nb.dy - 2 + neckWide * 0.4;
  final frontY = nb.dy + neckFront;
  final pts = <V>[
    k(150, frontY),
    if (vNeck > 0)
      v(150 - (150 - nx) * 0.5, ny + (frontY - ny) * 0.5)
    else
      v(150 - (150 - nx) * 0.62, frontY - (frontY - ny) * 0.12),
    k(nx, ny),
  ];
  for (final p in a.shoulderLine.skip(1)) {
    final t = (nb.dx - p.dx) / (nb.dx - a.shoulder.dx);
    pts.add(v(p.dx - t * ease * 0.5, p.dy - 1.6));
  }
  pts.add(k(a.shoulder.dx - ease * 0.5, a.shoulder.dy - 0.5));
  final top = a.armpit.dy + 4;
  final span = hemY - top;
  for (final y in [
    top,
    a.bustY,
    a.waistY - 18,
    a.waistY,
    a.waistY + 30,
    a.hipY,
    a.crotchY,
  ]) {
    if (y >= hemY - 6 || y < top) continue;
    final f = ((y - top) / span).clamp(0.0, 1.0);
    final inAtWaist = (y - a.waistY).abs() < 20 ? waistIn : 0;
    pts.add(v(a.torsoX(y) - ease - flare * f * f + inAtWaist, y));
  }
  pts.add(k(a.legOuterX(hemY) - ease - flare, hemY));
  pts.add(k(150, hemY + hemDip));
  return symShape(pts);
}

/// The left sleeve, from the shoulder seam to [hemY]. [easeOut] and
/// [easeIn] are room on the outer and inner side; [flare] widens the hem.
Path sleevePath(
  Anatomy a, {
  required double hemY,
  double easeOut = 3,
  double easeIn = 2,
  double flare = 0,
  double drop = 0,
}) {
  final outer = a.armOuter;
  final top = outer.first.dy;
  final innerTop = a.armpit.dy;
  final innerHem = math.max(hemY, innerTop + 8);
  final len = hemY - top;
  double fx(double y) => ((y - top) / len).clamp(0.0, 1.0);
  final pts = <V>[
    k(a.shoulder.dx + 1.5 + drop * 0.3, a.shoulder.dy - 1.8 + drop),
    v(outer.first.dx - easeOut * 0.7, outer.first.dy + 1 + drop * 0.5),
  ];
  for (final p in outer) {
    if (p.dy <= top + 4 || p.dy >= hemY - 6) continue;
    final f = fx(p.dy);
    pts.add(v(p.dx - easeOut - flare * f * f, p.dy));
  }
  final ox = Anatomy._xAt(outer, hemY) - easeOut - flare;
  final ix = Anatomy._xAt(a.armInner, innerHem) + easeIn + flare * 0.5;
  pts
    ..add(k(ox, hemY))
    ..add(k(ix, innerHem + (innerHem > hemY ? 0 : 1)));
  for (final p in a.armInner.reversed) {
    if (p.dy >= innerHem - 6 || p.dy <= innerTop + 4) continue;
    pts.add(v(p.dx + easeIn, p.dy));
  }
  pts
    ..add(k(a.armpit.dx + easeIn + 1, a.armpit.dy - 1))
    ..add(v(a.shoulder.dx + 9, a.shoulder.dy + 14 + drop * 0.5));
  return shape(pts);
}

/// A band at the end of a sleeve: a cuff, rib or turn-up.
Path cuffPath(
  Anatomy a,
  double hemY,
  double height,
  double easeOut,
  double easeIn,
) {
  final y0 = hemY - height;
  final innerHem = math.max(hemY, a.armpit.dy + 8);
  final innerTop = math.max(y0, a.armpit.dy + 2);
  return shape([
    k(Anatomy._xAt(a.armOuter, y0) - easeOut - 0.3, y0),
    k(Anatomy._xAt(a.armInner, innerTop) + easeIn + 0.3, innerTop),
    k(Anatomy._xAt(a.armInner, innerHem) + easeIn + 0.3, innerHem),
    k(Anatomy._xAt(a.armOuter, hemY) - easeOut - 0.3, hemY),
  ]);
}

/// Both sleeves, with optional cuffs and elbow folds.
void sleeves(
  Canvas canvas,
  Anatomy a,
  Cloth cloth, {
  required double hemY,
  double easeOut = 3,
  double easeIn = 2,
  double flare = 0,
  double cuff = 0,
  Cloth? cuffCloth,
  double sheen = 0,
  bool folds = true,
  double drop = 0,
}) {
  final left = sleevePath(
    a,
    hemY: hemY,
    easeOut: easeOut,
    easeIn: easeIn,
    flare: flare,
    drop: drop,
  );
  for (final flip in [false, true]) {
    final p = flip ? mirror(left) : left;
    paintCloth(canvas, p, cloth, sheen: sheen);
    canvas.save();
    if (flip) {
      canvas.translate(300, 0);
      canvas.scale(-1, 1);
    }
    if (cuff > 0) {
      final c = cuffPath(a, hemY, cuff, easeOut + flare, easeIn + flare * 0.5);
      paintCloth(canvas, c, cuffCloth ?? cloth.plain.tinted(cloth.rib));
    }
    // Folds at the elbow and where the sleeve meets the body.
    if (folds && hemY > a.armAt(0.5).$1.dy) {
      final e = a.armAt(0.5);
      fold(canvas, cloth, [
        v(e.$1.dx - easeOut + 2, e.$1.dy - 6),
        v((e.$1.dx + e.$2.dx) / 2, e.$1.dy - 2),
        v(e.$2.dx + easeIn - 2, e.$2.dy - 8),
      ]);
      fold(canvas, cloth, [
        v(e.$1.dx - easeOut + 3, e.$1.dy + 10),
        v((e.$1.dx + e.$2.dx) / 2 + 2, e.$1.dy + 8),
      ], strength: 0.7);
    }
    fold(canvas, cloth, [
      v(a.armpit.dx + easeIn - 2, a.armpit.dy + 4),
      v(a.armpit.dx - 8, a.armpit.dy + 14),
    ], strength: 0.8);
    canvas.restore();
  }
}

/// Rib or bound edge along a neckline.
void neckBand(
  Canvas canvas,
  Anatomy a,
  Cloth cloth, {
  double neckFront = 12,
  double neckWide = 1.5,
  double width = 3,
}) {
  final nb = a.neckBase;
  final nx = nb.dx - neckWide;
  final ny = nb.dy - 2 + neckWide * 0.4;
  final frontY = nb.dy + neckFront;
  final line = curve([
    v(nx, ny),
    v(150 - (150 - nx) * 0.62, frontY - (frontY - ny) * 0.12),
    v(150, frontY),
    v(mx(150 - (150 - nx) * 0.62), frontY - (frontY - ny) * 0.12),
    v(mx(nx), ny),
  ]);
  canvas.drawPath(line.shift(Offset(0, width * 0.5)), stroke(cloth.rib, width));
  canvas.drawPath(
    line.shift(Offset(0, width)),
    stroke(alpha(cloth.line, 0.6), 0.7),
  );
  canvas.drawPath(line, stroke(cloth.line, 1));
}

/// Two pointed collar pieces around the neck. [spread]: how far the points
/// reach. [open]: whether the top button is undone.
void shirtCollar(
  Canvas canvas,
  Anatomy a,
  Cloth cloth, {
  double spread = 1,
  double length = 1,
  double stand = 5,
}) {
  final nb = a.neckBase;
  final left = shape([
    k(nb.dx + 2.5, nb.dy - stand - 3),
    v(nb.dx - 5 * spread, nb.dy - 1),
    v(nb.dx - 9 * spread, nb.dy + 8 * length),
    k(nb.dx - 6 * spread, nb.dy + 22 * length),
    k(148.5, nb.dy + 12),
    v(nb.dx + 6, nb.dy + 1),
  ]);
  for (final p in [left, mirror(left)]) {
    canvas.drawPath(
      p.shift(const Offset(0.6, 2)),
      fill(alpha(shadowInk, 0.18)),
    );
    paintCloth(canvas, p, cloth, shade: 0.6);
  }
}

/// A row of buttons down the centre (or at [x]).
void buttonRow(
  Canvas canvas,
  Cloth cloth,
  double from,
  double to, {
  double x = 150,
  double every = 30,
  Color? colour,
}) {
  final c =
      colour ??
      (isDark(cloth.colour)
          ? lighter(cloth.colour, 0.25)
          : darker(cloth.colour, 0.12));
  for (var y = from; y <= to; y += every) {
    button(canvas, Offset(x, y), c, r: 1.7);
  }
}

/// A placket: two seam lines down the centre front.
void placket(
  Canvas canvas,
  Cloth cloth,
  double from,
  double to, {
  double w = 3.5,
}) {
  for (final dx in [-w, w]) {
    seam(canvas, cloth, curve([v(150 + dx, from), v(150 + dx, to)]));
  }
}

/// A patch pocket with a flap at [c].
void flapPocket(
  Canvas canvas,
  Cloth cloth,
  Offset c, {
  double w = 18,
  double h = 18,
  bool buttonOn = true,
}) {
  final pocket = shape([
    k(c.dx - w / 2, c.dy),
    k(c.dx + w / 2, c.dy),
    k(c.dx + w / 2, c.dy + h),
    v(c.dx, c.dy + h + 2),
    k(c.dx - w / 2, c.dy + h),
  ]);
  canvas.drawPath(pocket, stroke(alpha(cloth.line, 0.65), 0.9));
  seam(canvas, cloth, pocket, dashed: cloth.pattern == GarmentPattern.denim);
  final flap = shape([
    k(c.dx - w / 2 - 1, c.dy - 1),
    k(c.dx + w / 2 + 1, c.dy - 1),
    k(c.dx + w / 2 + 1, c.dy + 5),
    k(c.dx, c.dy + 8),
    k(c.dx - w / 2 - 1, c.dy + 5),
  ]);
  paintCloth(canvas, flap, cloth, shade: 0.4);
  if (buttonOn) button(canvas, Offset(c.dx, c.dy + 5), cloth.seam, r: 1.5);
}

/// Soft drape folds on a torso piece.
void torsoFolds(
  Canvas canvas,
  Anatomy a,
  Cloth cloth,
  double hemY, {
  double strength = 1,
}) {
  for (final flip in [false, true]) {
    double x(double v) => flip ? mx(v) : v;
    fold(canvas, cloth, [
      v(x(a.torsoX(a.waistY) + 4), a.waistY - 12),
      v(x(a.torsoX(a.waistY) + 9), a.waistY + 8),
      v(x(a.torsoX(a.waistY) + 7), math.min(hemY - 6, a.waistY + 30)),
    ], strength: strength);
    fold(canvas, cloth, [
      v(x(a.armpit.dx + 2), a.armpit.dy + 10),
      v(x(a.armpit.dx + 10), a.bustY + 6),
    ], strength: 0.7 * strength);
  }
}

/// The torso's shading band, for paintCloth.
Rect torsoBand(Anatomy a, double top, double bottom, double ease) =>
    Rect.fromLTRB(a.shoulder.dx - ease, top, mx(a.shoulder.dx - ease), bottom);

// ---------------------------------------------------------------------------
// Tops
// ---------------------------------------------------------------------------

void _tshirt(Canvas canvas, Anatomy a, Cloth c, {bool fitted = false}) {
  final hem = a.hipY - (fitted ? 14.0 : 8.0);
  final ease = fitted ? 2.8 : (a.isMan ? 3.5 : 3.2);
  final body = topPanel(a, hemY: hem, ease: ease, neckFront: 11);
  paintCloth(canvas, body, c, bands: [torsoBand(a, a.neckBase.dy, hem, ease)]);
  if (!fitted) torsoFolds(canvas, a, c, hem);
  sleeves(
    canvas,
    a,
    c,
    hemY: a.armpit.dy + (a.isMan ? 24 : 20),
    easeOut: fitted ? 2 : 3.5,
    easeIn: fitted ? 1.5 : 3,
    folds: false,
  );
  for (final flip in [false, true]) {
    final y = a.armpit.dy + (a.isMan ? 24 : 20);
    final l = curve([
      v(Anatomy._xAt(a.armOuter, y - 5) - 3, y - 5),
      v(Anatomy._xAt(a.armInner, y - 5) + 2.5, y - 4),
    ]);
    seam(canvas, c, flip ? mirror(l) : l);
  }
  neckBand(canvas, a, c, neckFront: 11);
  seam(
    canvas,
    c,
    both(curve([v(a.legOuterX(hem) - ease + 1, hem - 5), v(150, hem - 3)])),
  );
}

void _shirt(
  Canvas canvas,
  Anatomy a,
  Cloth c, {
  double? hemY,
  bool tuckFolds = true,
}) {
  final hem = hemY ?? a.hipY + 14;
  final body = topPanel(a, hemY: hem, ease: 5, neckFront: 14, hemDip: 7);
  paintCloth(canvas, body, c, bands: [torsoBand(a, a.neckBase.dy, hem, 5)]);
  if (tuckFolds) torsoFolds(canvas, a, c, hem);
  placket(canvas, c, a.neckBase.dy + 14, hem + 5);
  buttonRow(canvas, c, a.neckBase.dy + 24, hem - 8, every: 28);
  if (a.isMan) {
    flapPocket(
      canvas,
      c,
      Offset(mx(a.torsoX(a.bustY) + 22), a.bustY - 12),
      w: 18,
      h: 18,
      buttonOn: false,
    );
  }
  sleeves(
    canvas,
    a,
    c,
    hemY: a.wristY - 2,
    easeOut: 4,
    easeIn: 3,
    cuff: 10,
    cuffCloth: c,
  );
  shirtCollar(canvas, a, c);
}

void _polo(Canvas canvas, Anatomy a, Cloth c) {
  final hem = a.hipY - 4;
  final body = topPanel(a, hemY: hem, ease: 3.5, neckFront: 10);
  paintCloth(canvas, body, c, bands: [torsoBand(a, a.neckBase.dy, hem, 3.5)]);
  torsoFolds(canvas, a, c, hem, strength: 0.8);
  final sleeveHem = a.armpit.dy + 22;
  sleeves(
    canvas,
    a,
    c,
    hemY: sleeveHem,
    easeOut: 3.5,
    easeIn: 3,
    cuff: 6,
    folds: false,
  );
  final top = a.neckBase.dy + 10;
  placket(canvas, c, top, top + 34, w: 4);
  buttonRow(canvas, c, top + 10, top + 30, every: 12);
  shirtCollar(canvas, a, c.tinted(c.rib), spread: 1.25, length: 0.85, stand: 3);
  seam(
    canvas,
    c,
    both(curve([v(a.legOuterX(hem) - 2.5, hem - 5), v(150, hem - 3)])),
  );
}

void _blouse(Canvas canvas, Anatomy a, Cloth c) {
  final hem = a.hipY - 4;
  final body = topPanel(
    a,
    hemY: hem,
    ease: 5.5,
    neckFront: 44,
    vNeck: 1,
    neckWide: 4,
    flare: 4,
    waistIn: 2,
  );
  paintCloth(
    canvas,
    body,
    c,
    bands: [torsoBand(a, a.neckBase.dy, hem, 5)],
    sheen: 0.5,
  );
  for (final flip in [false, true]) {
    double x(double v) => flip ? mx(v) : v;
    fold(canvas, c, [
      v(x(a.shoulder.dx + 16), a.shoulder.dy - 4),
      v(x(124), a.bustY - 6),
      v(x(130), a.waistY - 10),
    ]);
    fold(canvas, c, [
      v(x(a.torsoX(a.waistY) + 2), a.waistY + 4),
      v(x(a.torsoX(a.waistY) + 8), hem - 4),
    ]);
  }
  // Wrap edge of the V.
  final nb = a.neckBase;
  canvas.drawPath(
    curve([v(nb.dx - 4, nb.dy - 0.4), v(140, nb.dy + 22), v(150, nb.dy + 44)]),
    stroke(alpha(c.seam, 0.9), 1.4),
  );
  sleeves(
    canvas,
    a,
    c,
    hemY: a.wristY - 4,
    easeOut: 6,
    easeIn: 5,
    flare: 4,
    cuff: 7,
    sheen: 0.5,
  );
}

void _hoodie(Canvas canvas, Anatomy a, Cloth c) {
  final hem = a.hipY + 18;
  final ease = 7.0;
  final body = topPanel(
    a,
    hemY: hem,
    ease: ease,
    neckFront: 16,
    neckWide: 4,
    hemDip: 0,
  );
  paintCloth(canvas, body, c, bands: [torsoBand(a, a.neckBase.dy, hem, ease)]);
  // Ribbed hem.
  final band = symShape([
    k(150, hem - 12),
    k(a.legOuterX(hem - 12) - ease, hem - 12),
    k(a.legOuterX(hem) - ease + 1, hem),
    k(150, hem),
  ]);
  paintCloth(canvas, band, c.plain.tinted(c.rib), shade: 0.8);
  // Kangaroo pocket.
  final py = hem - 70;
  final pocket = symShape([
    k(150, py),
    k(126, py),
    k(112, py + 34),
    k(114, py + 56),
    k(150, py + 56),
  ]);
  canvas.drawPath(pocket, stroke(alpha(c.line, 0.7), 0.9));
  seam(canvas, c, pocket.shift(const Offset(0, -1.5)));
  torsoFolds(canvas, a, c, hem - 12);
  sleeves(canvas, a, c, hemY: a.wristY - 1, easeOut: 6.5, easeIn: 5, cuff: 12);
  // Hood lying around the neck.
  final nb = a.neckBase;
  final hood = shape([
    k(nb.dx + 3, nb.dy - 12),
    v(nb.dx - 12, nb.dy - 6),
    v(nb.dx - 20, nb.dy + 8),
    v(nb.dx - 12, nb.dy + 20),
    k(148, nb.dy + 22),
    v(nb.dx + 2, nb.dy + 8),
  ]);
  for (final p in [hood, mirror(hood)]) {
    canvas.drawPath(p.shift(const Offset(0, 2)), fill(alpha(shadowInk, 0.2)));
    paintCloth(canvas, p, c, shade: 0.7);
    final inner = curve([
      v(nb.dx + 1, nb.dy - 8),
      v(nb.dx - 6, nb.dy + 8),
      v(146, nb.dy + 19),
    ]);
    canvas.drawPath(
      identical(p, hood) ? inner : mirror(inner),
      stroke(c.inside, 2.2),
    );
  }
  // Drawstrings.
  for (final flip in [false, true]) {
    double x(double v) => flip ? mx(v) : v;
    canvas.drawPath(
      curve([
        v(x(144), nb.dy + 22),
        v(x(143), nb.dy + 50),
        v(x(144.5), nb.dy + 72),
      ]),
      stroke(
        lighter(c.colour, isDark(c.colour) ? 0.55 : 0.0).withValues(alpha: 1),
        1.8,
      ),
    );
    canvas.drawRect(
      Rect.fromCenter(
        center: Offset(x(144.5), nb.dy + 75),
        width: 2.4,
        height: 6,
      ),
      fill(const Color(0xFFC9CBCF)),
    );
  }
}

void _sweater(Canvas canvas, Anatomy a, Cloth c) {
  final hem = a.hipY + 8;
  final ease = 5.5;
  final body = topPanel(a, hemY: hem, ease: ease, neckFront: 10, hemDip: 0);
  paintCloth(canvas, body, c, bands: [torsoBand(a, a.neckBase.dy, hem, ease)]);
  // Knit texture: fine vertical ribs.
  canvas.save();
  canvas.clipPath(body);
  final ribs = Path();
  for (var x = 60.0; x < 240; x += 5) {
    ribs
      ..moveTo(x, a.neckBase.dy)
      ..lineTo(x, hem);
  }
  canvas.drawPath(ribs, stroke(alpha(shadowInk, 0.06), 1.2));
  canvas.restore();
  final band = symShape([
    k(150, hem - 12),
    k(a.legOuterX(hem - 12) - ease, hem - 12),
    k(a.legOuterX(hem) - ease + 0.5, hem),
    k(150, hem),
  ]);
  paintCloth(canvas, band, c.plain.tinted(c.rib), shade: 0.8);
  _ribLines(canvas, band, c);
  torsoFolds(canvas, a, c, hem - 12);
  sleeves(canvas, a, c, hemY: a.wristY - 1, easeOut: 5, easeIn: 4, cuff: 11);
  neckBand(canvas, a, c, neckFront: 10, width: 5);
}

void _ribLines(Canvas canvas, Path band, Cloth c) {
  canvas.save();
  canvas.clipPath(band);
  final b = band.getBounds();
  final p = Path();
  for (var x = b.left; x < b.right; x += 2.6) {
    p
      ..moveTo(x, b.top)
      ..lineTo(x, b.bottom);
  }
  canvas.drawPath(p, stroke(alpha(shadowInk, 0.14), 0.7));
  canvas.restore();
}

void _tankTop(Canvas canvas, Anatomy a, Cloth c) {
  final nb = a.neckBase;
  final hem = a.hipY - 8;
  final strapIn = nb.dx - 6;
  final strapOut = nb.dx - 18;
  final half = <V>[
    k(150, nb.dy + 34),
    v(140, nb.dy + 26),
    v(strapIn + 1, nb.dy + 8),
    k(strapIn, nb.dy + 1),
    k(strapOut, nb.dy + 6),
    v(strapOut - 2, nb.dy + 24),
    v(a.armpit.dx - 4, a.armpit.dy - 2),
    k(a.torsoX(a.armpit.dy + 8) - 1.2, a.armpit.dy + 8),
    for (final y in [a.bustY, a.waistY - 18, a.waistY, a.waistY + 30])
      v(a.torsoX(y) - 1.4, y),
    k(a.legOuterX(hem) - 1.5, hem),
    k(150, hem + 1),
  ];
  final body = symShape(half);
  paintCloth(canvas, body, c, bands: [torsoBand(a, nb.dy, hem, 0)]);
  // Bound edges.
  for (final flip in [false, true]) {
    final edge = curve([half[4], half[5], half[6], half[7]]);
    seam(canvas, c, flip ? mirror(edge) : edge);
  }
  seam(
    canvas,
    c,
    curve([half[2].mirrored, half[1].mirrored, half[0], half[1], half[2]])
        .shift(const Offset(0, 2.5)),
  );
  fold(canvas, c, [v(150, a.bustY + 4), v(150, a.waistY - 10)], strength: 0.4);
}

// ---------------------------------------------------------------------------
// Outerwear
// ---------------------------------------------------------------------------

/// One front panel of an open jacket (the left; mirror for the right).
/// [closeY]: where the fronts meet (a button), or null if worn open with
/// [gap] between the fronts at the hem.
Path frontPanel(
  Anatomy a, {
  required double hemY,
  double ease = 7,
  double flare = 0,
  double? closeY,
  double gap = 12,
  double neckWide = 3,
  double hemCurve = 0,
}) {
  final nb = a.neckBase;
  final nx = nb.dx - neckWide;
  final ny = nb.dy - 3;
  final pts = <V>[k(nx, ny)];
  for (final p in a.shoulderLine.skip(1)) {
    final t = (nb.dx - p.dx) / (nb.dx - a.shoulder.dx);
    pts.add(v(p.dx - t * ease * 0.6, p.dy - 2));
  }
  pts.add(k(a.shoulder.dx - ease * 0.6, a.shoulder.dy - 1));
  final top = a.armpit.dy + 4;
  for (final y in [top, a.bustY, a.waistY, a.hipY, a.crotchY, a.kneeY - 40]) {
    if (y >= hemY - 8) continue;
    final f = ((y - top) / (hemY - top)).clamp(0.0, 1.0);
    pts.add(v(a.legOuterX(y) - ease - flare * f * f, y));
  }
  pts.add(k(a.legOuterX(hemY) - ease - flare, hemY));
  if (closeY != null) {
    pts
      ..add(k(150 - 2 - hemCurve, hemY + hemCurve * 0.4))
      ..add(v(151, (closeY + hemY) / 2))
      ..add(k(152, closeY));
  } else {
    pts
      ..add(k(150 - gap / 2, hemY))
      ..add(v(150 - gap / 2 + 1, (nb.dy + 30 + hemY) / 2));
  }
  pts.add(
    v(
      150 - (150 - nx) * 0.45,
      closeY == null ? nb.dy + 24 : (ny + (closeY)) / 2 - 10,
    ),
  );
  pts.add(k(nx + 3, ny + 5));
  return shape(pts);
}

/// Notched lapels and collar down to [closeY].
Path lapelPath(
  Anatomy a,
  double closeY, {
  double width = 1,
  bool peak = false,
}) {
  final nb = a.neckBase;
  final nx = nb.dx - 3;
  return shape([
    k(nx + 4, nb.dy - 9),
    v(nx - 6, nb.dy - 3),
    k(nx - 12 * width, nb.dy + 20),
    k(nx - 7 * width, nb.dy + 26),
    k(nx - (peak ? 26 : 22) * width, nb.dy + (peak ? 32 : 38)),
    v(132 - 4 * width, (nb.dy + 40 + closeY) / 2),
    k(151, closeY),
    v(150 - (150 - nx) * 0.45, (nb.dy + closeY) / 2 - 10),
    v(nx + 3, nb.dy + 4),
  ]);
}

void _openJacket(
  Canvas canvas,
  Anatomy a,
  Cloth c, {
  required double hemY,
  double ease = 7,
  double flare = 0,
  double? closeY,
  double gap = 12,
  double sheen = 0,
  double sleeveEase = 6,
  double cuff = 0,
  Cloth? cuffCloth,
  double sleeveHemUp = 3,
}) {
  final left = frontPanel(
    a,
    hemY: hemY,
    ease: ease,
    flare: flare,
    closeY: closeY,
    gap: gap,
  );
  // Lining at the back of the neck, seen between the fronts.
  final nb = a.neckBase;
  final lining = symShape([
    k(150, nb.dy - 6),
    k(nb.dx - 2, nb.dy - 4),
    k(nb.dx + 2, nb.dy + 10),
    k(150, nb.dy + 6),
  ]);
  canvas.drawPath(lining, fill(c.inside));
  // The right front laps over the left.
  final band = Rect.fromLTRB(a.shoulder.dx - ease, nb.dy, 150, hemY);
  paintCloth(canvas, left, c, bands: [band], sheen: sheen);
  paintCloth(
    canvas,
    mirror(left),
    c,
    bands: [Rect.fromLTRB(150, nb.dy, mx(a.shoulder.dx - ease), hemY)],
    sheen: sheen,
  );
  sleeves(
    canvas,
    a,
    c,
    hemY: a.wristY - sleeveHemUp,
    easeOut: sleeveEase,
    easeIn: sleeveEase - 1.5,
    cuff: cuff,
    cuffCloth: cuffCloth,
    sheen: sheen,
  );
}

void _blazer(Canvas canvas, Anatomy a, Cloth c) {
  final hem = a.crotchY + 10;
  final close = a.waistY + 6;
  _openJacket(canvas, a, c, hemY: hem, ease: 6, flare: 3, closeY: close);
  // Fronts curving away below the button.
  final lapel = lapelPath(a, close);
  for (final p in [lapel, mirror(lapel)]) {
    canvas.drawPath(p.shift(const Offset(1, 2)), fill(alpha(shadowInk, 0.2)));
    paintCloth(canvas, p, c, shade: 0.6);
  }
  button(canvas, Offset(150, close + 3), darker(c.colour, 0.3), r: 2.4);
  for (final flip in [false, true]) {
    double x(double v) => flip ? mx(v) : v;
    // Flap pockets and darts.
    final py = a.hipY - 4;
    final flap = shape([
      k(x(a.legOuterX(py) - 1), py),
      k(x(a.legOuterX(py) + 24), py - 1),
      k(x(a.legOuterX(py) + 24), py + 6),
      k(x(a.legOuterX(py) - 1), py + 7),
    ]);
    paintCloth(canvas, flap, c, shade: 0.4);
    seam(
      canvas,
      c,
      curve([
        v(x(a.torsoX(a.bustY) + 18), a.bustY + 10),
        v(x(a.torsoX(a.waistY) + 14), a.waistY + 30),
      ]),
    );
  }
}

void _denimJacket(Canvas canvas, Anatomy a, Cloth c) {
  final hem = a.waistY + 36;
  _openJacket(
    canvas,
    a,
    c,
    hemY: hem,
    ease: 7,
    gap: 22,
    sleeveEase: 6.5,
    cuff: 10,
    cuffCloth: c,
  );
  final nb = a.neckBase;
  for (final flip in [false, true]) {
    Path f(Path p) => flip ? mirror(p) : p;
    double x(double v) => flip ? mx(v) : v;
    // Waistband, yoke, panel seams.
    final band = shape([
      k(x(a.legOuterX(hem - 10) - 7), hem - 10),
      k(x(150 - 11), hem - 10),
      k(x(150 - 11), hem),
      k(x(a.legOuterX(hem) - 7), hem),
    ]);
    paintCloth(canvas, band, c, shade: 0.5);
    seam(canvas, c, band, dashed: true);
    seam(
      canvas,
      c,
      f(
        curve([
          v(a.shoulder.dx, a.armpit.dy - 8),
          v(128, a.armpit.dy - 2),
          v(139, a.armpit.dy),
        ]),
      ),
      dashed: true,
    );
    seam(
      canvas,
      c,
      f(curve([v(124, a.bustY + 14), v(124, hem - 10)])),
      dashed: true,
    );
    flapPocket(canvas, c, Offset(x(124), a.bustY - 16), w: 20, h: 22);
    button(
      canvas,
      Offset(x(150 - 15), a.waistY - 30),
      const Color(0xFFB8925A),
      r: 1.9,
    );
    button(
      canvas,
      Offset(x(150 - 15), a.waistY + 4),
      const Color(0xFFB8925A),
      r: 1.9,
    );
    seam(
      canvas,
      c,
      f(curve([v(150 - 12, nb.dy + 26), v(150 - 12, hem - 10)])),
      dashed: true,
    );
  }
  shirtCollar(canvas, a, c, spread: 1.5, length: 1.1, stand: 6);
}

void _leatherJacket(Canvas canvas, Anatomy a, Cloth c) {
  final hem = a.waistY + 40;
  _openJacket(
    canvas,
    a,
    c,
    hemY: hem,
    ease: 6,
    gap: 20,
    sheen: 1,
    sleeveEase: 6,
  );
  // Wide biker lapels.
  final nb = a.neckBase;
  final lapel = shape([
    k(nb.dx + 3, nb.dy - 9),
    v(nb.dx - 8, nb.dy - 2),
    k(nb.dx - 30, nb.dy + 26),
    k(nb.dx - 18, nb.dy + 64),
    k(150 - 10, nb.dy + 74),
    v(150 - 14, nb.dy + 34),
    k(nb.dx + 2, nb.dy + 4),
  ]);
  for (final flip in [false, true]) {
    final p = flip ? mirror(lapel) : lapel;
    canvas.drawPath(p.shift(const Offset(1, 2)), fill(alpha(shadowInk, 0.25)));
    paintCloth(canvas, p, c, sheen: 1, shade: 0.6);
    double x(double v) => flip ? mx(v) : v;
    // Snaps, zip pocket, belt.
    button(
      canvas,
      Offset(x(nb.dx - 26), nb.dy + 28),
      const Color(0xFFC9CBCF),
      r: 1.8,
    );
    canvas.drawPath(
      curve([
        v(x(a.torsoX(a.waistY) + 6), a.waistY - 6),
        v(x(a.torsoX(a.waistY) + 22), a.waistY + 18),
      ]),
      stroke(const Color(0xFFB9BBBF), 1.4),
    );
    final belt = shape([
      k(x(a.legOuterX(hem - 9) - 6), hem - 9),
      k(x(140), hem - 9),
      k(x(140), hem),
      k(x(a.legOuterX(hem) - 6), hem),
    ]);
    paintCloth(canvas, belt, c, sheen: 1, shade: 0.5);
  }
  canvas.drawRect(
    Rect.fromCenter(
      center: Offset(mx(140) - 4, hem - 4.5),
      width: 8,
      height: 9,
    ),
    stroke(const Color(0xFFC9CBCF), 1.4),
  );
  // Zips at the cuffs.
  for (final flip in [false, true]) {
    final y = a.wristY - 3;
    final x0 = Anatomy._xAt(a.armOuter, y) - 6;
    final l = curve([v(x0 + 2, y - 16), v(x0 + 1, y)]);
    canvas.drawPath(flip ? mirror(l) : l, stroke(const Color(0xFFB9BBBF), 1.2));
  }
}

void _overshirt(Canvas canvas, Anatomy a, Cloth c) {
  final hem = a.hipY + 24;
  _openJacket(
    canvas,
    a,
    c,
    hemY: hem,
    ease: 6.5,
    gap: 16,
    sleeveEase: 6,
    cuff: 10,
    cuffCloth: c,
  );
  final nb = a.neckBase;
  for (final flip in [false, true]) {
    double x(double v) => flip ? mx(v) : v;
    flapPocket(canvas, c, Offset(x(126), a.bustY - 14), w: 20, h: 20);
    for (var y = nb.dy + 34; y < hem - 10; y += 30) {
      button(canvas, Offset(x(150 - 12), y), c.seam, r: 1.8);
    }
  }
  shirtCollar(canvas, a, c, spread: 1.3, length: 1, stand: 6);
}

void _coat(Canvas canvas, Anatomy a, Cloth c) {
  final hem = a.kneeY + 16;
  final close = a.waistY + 2;
  _openJacket(
    canvas,
    a,
    c,
    hemY: hem,
    ease: 9,
    flare: 14,
    closeY: close,
    sleeveEase: 7.5,
    cuff: 12,
    cuffCloth: c,
  );
  final lapel = lapelPath(a, close, width: 1.25);
  for (final p in [lapel, mirror(lapel)]) {
    canvas.drawPath(p.shift(const Offset(1, 2)), fill(alpha(shadowInk, 0.2)));
    paintCloth(canvas, p, c, shade: 0.6);
  }
  // Belt tied at the waist.
  final y = a.waistY - 4;
  final belt = symShape([
    k(150, y),
    k(a.torsoX(y) - 9, y),
    k(a.torsoX(y + 10) - 9, y + 10),
    k(150, y + 10),
  ]);
  paintCloth(canvas, belt, c, shade: 0.6);
  final tie = shape([
    k(146, y + 6),
    k(154, y + 6),
    k(160, y + 56),
    k(152, y + 58),
  ]);
  paintCloth(canvas, tie, c, shade: 0.5);
  for (final flip in [false, true]) {
    double x(double v) => flip ? mx(v) : v;
    button(
      canvas,
      Offset(x(138), a.bustY + 10),
      darker(c.colour, 0.35),
      r: 2.4,
    );
    button(canvas, Offset(x(138), close + 30), darker(c.colour, 0.35), r: 2.4);
    fold(canvas, c, [
      v(x(a.legOuterX(a.hipY) + 6), a.hipY + 20),
      v(x(a.legOuterX(a.kneeY) + 2), hem - 6),
    ]);
    fold(canvas, c, [v(x(134), close + 50), v(x(128), hem - 4)], strength: 0.7);
  }
}

void _trackJacket(Canvas canvas, Anatomy a, Cloth c) {
  final hem = a.hipY + 4;
  final ease = 6.0;
  final body = topPanel(
    a,
    hemY: hem,
    ease: ease,
    neckFront: 0,
    neckWide: 1,
    hemDip: 0,
  );
  paintCloth(canvas, body, c, bands: [torsoBand(a, a.neckBase.dy, hem, ease)]);
  final band = symShape([
    k(150, hem - 10),
    k(a.legOuterX(hem - 10) - ease, hem - 10),
    k(a.legOuterX(hem) - ease + 0.5, hem),
    k(150, hem),
  ]);
  paintCloth(canvas, band, c.plain.tinted(c.rib), shade: 0.7);
  _ribLines(canvas, band, c);
  torsoFolds(canvas, a, c, hem - 10);
  sleeves(canvas, a, c, hemY: a.wristY - 1, easeOut: 5.5, easeIn: 4, cuff: 10);
  // Contrast stripes down the sleeves.
  final stripe = isLight(c.colour)
      ? const Color(0xFF2E3B53)
      : const Color(0xFFF4F1EA);
  for (final flip in [false, true]) {
    final y0 = a.shoulder.dy + 4;
    final y1 = a.wristY - 12;
    final pts = [
      for (final y in [y0, (y0 + y1) / 2, y1])
        v(Anatomy._xAt(a.armOuter, y) - 5.5 + 3, y),
    ];
    final l = curve(pts);
    final p = flip ? mirror(l) : l;
    canvas.drawPath(p, stroke(stripe, 2.2));
    canvas.drawPath(p.shift(Offset(flip ? -4 : 4, 0)), stroke(stripe, 2.2));
  }
  // Stand collar and zip.
  final nb = a.neckBase;
  final collar = symShape([
    k(150, nb.dy - 10),
    k(nb.dx + 3, nb.dy - 12),
    k(nb.dx - 1, nb.dy + 2),
    k(150, nb.dy + 4),
  ]);
  paintCloth(canvas, collar, c, shade: 0.6);
  canvas.drawPath(
    curve([v(150, nb.dy - 10), v(150, hem)]),
    stroke(darker(c.colour, 0.4), 2),
  );
  canvas.drawPath(
    curve([v(150, nb.dy - 10), v(150, hem)]),
    stroke(alpha(const Color(0xFFC9CBCF), 0.7), 0.7),
  );
  canvas.drawRRect(
    RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(152.5, nb.dy + 8), width: 3.5, height: 9),
      const Radius.circular(1.2),
    ),
    fill(const Color(0xFFC9CBCF)),
  );
}

// ---------------------------------------------------------------------------
// Dresses
// ---------------------------------------------------------------------------

/// A dress: bodice to the waist, then a skirt to [hemY] that is [flare]
/// wider than the hips at the hem.
Path dressPath(
  Anatomy a, {
  required double hemY,
  double flare = 14,
  double neckFront = 14,
  double neckWide = 2,
  bool vNeck = false,
  double straps = 0,
}) {
  final nb = a.neckBase;
  final nx = nb.dx - neckWide;
  final ny = nb.dy - 2 + neckWide * 0.4;
  final frontY = nb.dy + neckFront;
  final pts = <V>[
    k(150, frontY),
    if (vNeck)
      v(150 - (150 - nx) * 0.5, ny + (frontY - ny) * 0.5)
    else
      v(150 - (150 - nx) * 0.62, frontY - (frontY - ny) * 0.12),
    k(nx, ny),
  ];
  if (straps > 0) {
    pts
      ..add(k(nx - straps, ny + 3))
      ..add(v(nx - straps - 3, ny + 26))
      ..add(v(a.armpit.dx - 3, a.armpit.dy - 2));
  } else {
    for (final p in a.shoulderLine.skip(1)) {
      final t = (nb.dx - p.dx) / (nb.dx - a.shoulder.dx);
      pts.add(v(p.dx - t, p.dy - 1.6));
    }
    pts.add(k(a.shoulder.dx - 1, a.shoulder.dy - 0.5));
  }
  pts
    ..add(k(a.torsoX(a.armpit.dy + 6) - 1.5, a.armpit.dy + 6))
    ..add(v(a.torsoX(a.bustY) - 2, a.bustY))
    ..add(v(a.torsoX(a.waistY) - 1.5, a.waistY));
  final skirtTop = a.waistY;
  for (final y in [
    a.waistY + 30,
    a.hipY,
    a.crotchY + 20,
    a.kneeY,
    a.kneeY + 90,
  ]) {
    if (y >= hemY - 10) continue;
    final f = (y - skirtTop) / (hemY - skirtTop);
    pts.add(v(a.legOuterX(y) - 3 - flare * f * f * 0.9, y));
  }
  pts
    ..add(k(a.legOuterX(hemY) - 3 - flare, hemY))
    ..add(v(130, hemY + 3))
    ..add(k(150, hemY + 4));
  return symShape(pts);
}

/// Shading bands for a dress: the bodice, then each half of the skirt.
List<Rect> _dressBands(Anatomy a, double hemY, double flare) => [
  Rect.fromLTRB(a.shoulder.dx, a.neckBase.dy, mx(a.shoulder.dx), a.waistY + 10),
  Rect.fromLTRB(a.legOuterX(hemY) - flare - 3, a.waistY, 150, hemY),
  Rect.fromLTRB(150, a.waistY, mx(a.legOuterX(hemY) - flare - 3), hemY),
];

void _skirtFolds(
  Canvas canvas,
  Anatomy a,
  Cloth c,
  double hemY,
  double flare, {
  int count = 3,
}) {
  for (final flip in [false, true]) {
    double x(double v) => flip ? mx(v) : v;
    for (var i = 0; i < count; i++) {
      final f = (i + 1) / (count + 1);
      final topX =
          a.torsoX(a.waistY + 30) + (150 - a.torsoX(a.waistY + 30)) * f;
      final botX =
          (a.legOuterX(hemY) - flare) + (150 - (a.legOuterX(hemY) - flare)) * f;
      fold(canvas, c, [
        v(x(topX), a.waistY + 40),
        v(x((topX + botX) / 2), (a.waistY + hemY) / 2 + 10),
        v(x(botX), hemY - 2),
      ], strength: 0.8);
    }
  }
}

void _waistSeam(Canvas canvas, Anatomy a, Cloth c, {double tie = 0}) {
  final y = a.waistY;
  seam(canvas, c, both(curve([v(a.torsoX(y) - 1, y), v(150, y + 2)])));
  if (tie > 0) {
    final band = symShape([
      k(150, y - 4),
      k(a.torsoX(y - 4) - 1.5, y - 4),
      k(a.torsoX(y + 4) - 1.5, y + 4),
      k(150, y + 4),
    ]);
    paintCloth(canvas, band, c, shade: 0.5);
    final ends = shape([
      k(156, y + 2),
      k(162, y + 3),
      k(170, y + 44),
      k(163, y + 46),
    ]);
    paintCloth(canvas, ends, c, shade: 0.5);
    final bow = shape([
      k(152, y - 5),
      v(166, y - 9),
      v(168, y + 4),
      k(152, y + 4),
    ]);
    paintCloth(canvas, bow, c, shade: 0.5);
  }
}

void _miniDress(Canvas canvas, Anatomy a, Cloth c) {
  final hem = a.crotchY + 46;
  final flare = 12.0;
  final d = dressPath(a, hemY: hem, flare: flare, neckFront: 20);
  paintCloth(canvas, d, c, bands: _dressBands(a, hem, flare));
  _skirtFolds(canvas, a, c, hem, flare, count: 2);
  _waistSeam(canvas, a, c);
  sleeves(
    canvas,
    a,
    c,
    hemY: a.armpit.dy + 10,
    easeOut: 4,
    easeIn: 3,
    flare: 3,
    folds: false,
  );
  neckBand(canvas, a, c, neckFront: 20, width: 2);
}

void _midiDress(Canvas canvas, Anatomy a, Cloth c) {
  final hem = a.kneeY + 78;
  final flare = 20.0;
  final d = dressPath(
    a,
    hemY: hem,
    flare: flare,
    neckFront: 44,
    vNeck: true,
    neckWide: 4,
  );
  paintCloth(canvas, d, c, bands: _dressBands(a, hem, flare));
  _skirtFolds(canvas, a, c, hem, flare);
  // Wrap: the overlap crossing the skirt.
  canvas.drawPath(
    curve([
      v(mx(a.torsoX(a.waistY) - 1), a.waistY + 2),
      v(160, a.hipY),
      v(138, hem + 3),
    ]),
    stroke(alpha(c.line, 0.7), 1),
  );
  _waistSeam(canvas, a, c, tie: 1);
  // Flutter sleeves.
  sleeves(
    canvas,
    a,
    c,
    hemY: a.armpit.dy + 16,
    easeOut: 5,
    easeIn: 4,
    flare: 7,
    folds: false,
  );
  canvas.drawPath(
    curve([
      v(a.neckBase.dx - 4, a.neckBase.dy - 0.4),
      v(141, a.neckBase.dy + 22),
      v(150, a.neckBase.dy + 44),
    ]),
    stroke(alpha(c.seam, 0.9), 1.2),
  );
}

void _maxiDress(Canvas canvas, Anatomy a, Cloth c) {
  final hem = a.soleY - 18;
  final flare = 28.0;
  final d = dressPath(a, hemY: hem, flare: flare, neckFront: 8, neckWide: 0.5);
  paintCloth(canvas, d, c, bands: _dressBands(a, hem, flare), sheen: 0.4);
  _skirtFolds(canvas, a, c, hem, flare, count: 4);
  // Tiers.
  for (final f in [0.38, 0.7]) {
    final y = a.waistY + (hem - a.waistY) * f;
    final x0 = a.legOuterX(y) - 3 - flare * f * f * 0.9;
    seam(
      canvas,
      c,
      both(curve([v(x0, y), v(110 + 20 * f, y + 2), v(150, y + 3)])),
    );
  }
  _waistSeam(canvas, a, c, tie: 1);
  sleeves(
    canvas,
    a,
    c,
    hemY: a.wristY - 3,
    easeOut: 5,
    easeIn: 4,
    flare: 4,
    cuff: 6,
    sheen: 0.4,
  );
  neckBand(canvas, a, c, neckFront: 8, neckWide: 0.5, width: 2.5);
}

void _shirtDress(Canvas canvas, Anatomy a, Cloth c) {
  final hem = a.kneeY + 14;
  final flare = 12.0;
  final d = dressPath(a, hemY: hem, flare: flare, neckFront: 14, neckWide: 1.5);
  paintCloth(canvas, d, c, bands: _dressBands(a, hem, flare));
  _skirtFolds(canvas, a, c, hem, flare, count: 2);
  placket(canvas, c, a.neckBase.dy + 14, hem + 3);
  buttonRow(canvas, c, a.neckBase.dy + 24, hem - 10, every: 30);
  // Belt.
  final y = a.waistY;
  final belt = symShape([
    k(150, y - 5),
    k(a.torsoX(y - 5) - 2, y - 5),
    k(a.torsoX(y + 5) - 2, y + 5),
    k(150, y + 5),
  ]);
  paintCloth(canvas, belt, c.tinted(darker(c.colour, 0.25)).plain, shade: 0.5);
  canvas.drawRect(
    Rect.fromCenter(center: Offset(150, y), width: 9, height: 12),
    stroke(const Color(0xFFC9A25C), 1.6),
  );
  // Sleeves rolled to the elbow.
  final e = a.armAt(0.5).$1.dy + 6;
  sleeves(
    canvas,
    a,
    c,
    hemY: e,
    easeOut: 5,
    easeIn: 4,
    cuff: 9,
    cuffCloth: c,
    folds: false,
  );
  shirtCollar(canvas, a, c);
}

void _robe(Canvas canvas, Anatomy a, Cloth c) {
  final hem = a.soleY - 12;
  final nb = a.neckBase;
  // Straight and loose from the shoulders.
  final half = <V>[
    k(150, nb.dy + 10),
    v(142, nb.dy + 8),
    k(nb.dx - 1, nb.dy - 2),
    for (final p in a.shoulderLine.skip(1)) v(p.dx - 2, p.dy - 2),
    k(a.shoulder.dx - 3, a.shoulder.dy - 1),
    v(a.torsoX(a.armpit.dy + 10) - 7, a.armpit.dy + 10),
    v(a.torsoX(a.waistY) - 9, a.waistY),
    v(a.legOuterX(a.hipY) - 9, a.hipY),
    v(a.legOuterX(a.kneeY) - 18, a.kneeY),
    k(a.legOuterX(hem) - 30, hem),
    v(130, hem + 2),
    k(150, hem + 3),
  ];
  final body = symShape(half);
  final flare = 30.0;
  paintCloth(canvas, body, c, bands: _dressBands(a, hem, flare));
  _skirtFolds(canvas, a, c, hem, flare, count: 3);
  // Front trim and neckline.
  final trim = isLight(c.colour)
      ? darker(c.colour, 0.18)
      : lighter(c.colour, 0.18);
  canvas.drawPath(
    curve([v(150, nb.dy + 10), v(150, hem + 2)]),
    stroke(alpha(trim, 0.9), 2.4),
  );
  neckBand(canvas, a, c.tinted(trim), neckFront: 10, neckWide: 1, width: 2.5);
  // Wide sleeves to the wrist.
  sleeves(
    canvas,
    a,
    c,
    hemY: a.wristY + 2,
    easeOut: 8,
    easeIn: 6,
    flare: 6,
    cuff: 8,
    cuffCloth: c.tinted(trim),
  );
}
