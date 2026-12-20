part of 'figure.dart';

// ---------------------------------------------------------------------------
// Every template
// ---------------------------------------------------------------------------

/// Draws a garment template in [colour] and [pattern] on [figure]'s body.
///
/// To add a template: add it to [GarmentType], then a case here that draws
/// it from the figure's landmarks (see docs/model-garments.md).
void paintGarment(
  Canvas canvas,
  GarmentType type,
  Color colour, {
  GarmentPattern pattern = GarmentPattern.plain,
  ModelFigure figure = ModelFigure.woman,
  Color skin = const Color(0xFFC99A78),
}) {
  final a = Anatomy.of(figure);
  final c = Cloth(colour, pattern);
  switch (type) {
    case GarmentType.tshirt:
      _tshirt(canvas, a, c);
    case GarmentType.shirt:
      _shirt(canvas, a, c);
    case GarmentType.polo:
      _polo(canvas, a, c);
    case GarmentType.blouse:
      _blouse(canvas, a, c);
    case GarmentType.hoodie:
      _hoodie(canvas, a, c);
    case GarmentType.sweater:
      _sweater(canvas, a, c);
    case GarmentType.tankTop:
      _tankTop(canvas, a, c);
    case GarmentType.blazer:
      _blazer(canvas, a, c);
    case GarmentType.denimJacket:
      _denimJacket(canvas, a, c);
    case GarmentType.leatherJacket:
      _leatherJacket(canvas, a, c);
    case GarmentType.overshirt:
      _overshirt(canvas, a, c);
    case GarmentType.coat:
      _coat(canvas, a, c);
    case GarmentType.trackJacket:
      _trackJacket(canvas, a, c);
    case GarmentType.miniDress:
      _miniDress(canvas, a, c);
    case GarmentType.midiDress:
      _midiDress(canvas, a, c);
    case GarmentType.maxiDress:
      _maxiDress(canvas, a, c);
    case GarmentType.shirtDress:
      _shirtDress(canvas, a, c);
    case GarmentType.robe:
      _robe(canvas, a, c);
    case GarmentType.straightJeans ||
        GarmentType.skinnyJeans ||
        GarmentType.wideLegJeans:
      _jeans(canvas, a, c, type);
    case GarmentType.trousers:
      _trousers(canvas, a, c);
    case GarmentType.joggers:
      _joggers(canvas, a, c);
    case GarmentType.leggings:
      _leggings(canvas, a, c);
    case GarmentType.miniSkirt ||
        GarmentType.pleatedSkirt ||
        GarmentType.midiSkirt:
      _skirt(canvas, a, c, type);
    case GarmentType.shorts:
      _shorts(canvas, a, c);
    case GarmentType.sneakers ||
        GarmentType.heels ||
        GarmentType.boots ||
        GarmentType.loafers ||
        GarmentType.sandals ||
        GarmentType.heeledSandals:
      _shoes(canvas, a, c, type, skin);
    case GarmentType.bag:
      _bag(canvas, a, c, skin);
    case GarmentType.watch:
      _watch(canvas, a, c);
    case GarmentType.sunglasses:
      paintSunglasses(canvas, a, frame: colour);
    case GarmentType.cap:
      _cap(canvas, a, c);
  }
}

/// Whether [type] is worn over the hair (a cap, sunglasses), so its layer
/// goes above the hair rather than under it.
bool overHair(GarmentType type) =>
    type == GarmentType.cap || type == GarmentType.sunglasses;

/// The plain grey base layers shown when the top or bottom slot is empty:
/// a fitted tee, and leggings for her or joggers for him.
const baseTopColour = Color(0xFFA3A7AC);
const baseBottomColour = Color(0xFF6E7379);

void paintBaseTop(Canvas canvas, ModelFigure figure) => _tshirt(
  canvas,
  Anatomy.of(figure),
  const Cloth(baseTopColour),
  fitted: true,
);

void paintBaseBottom(Canvas canvas, ModelFigure figure) {
  final a = Anatomy.of(figure);
  if (a.isMan) {
    _joggers(canvas, a, const Cloth(baseBottomColour));
  } else {
    _leggings(canvas, a, const Cloth(baseBottomColour));
  }
}

/// Where [type] sits on the canvas, for cropping product pictures.
Rect garmentBounds(GarmentType type, [ModelFigure figure = ModelFigure.woman]) {
  final a = Anatomy.of(figure);
  final arms = a.armOuter.map((p) => p.dx).reduce(math.min) - 10;
  final nb = a.neckBase.dy - 16;
  Rect sym(double left, double top, double bottom) =>
      Rect.fromLTRB(left, top, mx(left), bottom);
  return switch (type) {
    GarmentType.tankTop => sym(a.shoulder.dx - 4, nb, a.hipY),
    GarmentType.tshirt || GarmentType.polo => sym(arms + 2, nb, a.hipY + 4),
    GarmentType.shirt ||
    GarmentType.blouse ||
    GarmentType.hoodie ||
    GarmentType.sweater ||
    GarmentType.trackJacket ||
    GarmentType.denimJacket ||
    GarmentType.leatherJacket ||
    GarmentType.overshirt ||
    GarmentType.blazer => sym(arms - 2, nb, a.crotchY + 30),
    GarmentType.coat => sym(arms - 14, nb, a.kneeY + 24),
    GarmentType.miniDress ||
    GarmentType.shirtDress => sym(arms - 10, nb, a.kneeY + 24),
    GarmentType.midiDress => sym(arms - 18, nb, a.kneeY + 90),
    GarmentType.maxiDress || GarmentType.robe => sym(arms - 26, nb, a.soleY),
    GarmentType.shorts ||
    GarmentType.miniSkirt => sym(a.hipX - 18, riseY(a) - 6, a.crotchY + 70),
    GarmentType.pleatedSkirt ||
    GarmentType.midiSkirt => sym(a.hipX - 28, riseY(a) - 6, a.kneeY + 90),
    GarmentType.straightJeans ||
    GarmentType.skinnyJeans ||
    GarmentType.wideLegJeans ||
    GarmentType.trousers ||
    GarmentType.joggers ||
    GarmentType.leggings => sym(a.hipX - 26, a.waistY - 8, a.soleY),
    GarmentType.sneakers ||
    GarmentType.heels ||
    GarmentType.loafers ||
    GarmentType.sandals ||
    GarmentType.heeledSandals => sym(a.foot.first.x - 18, a.ankleY - 12, a.soleY + 8),
    GarmentType.boots => sym(a.foot.first.x - 18, a.ankleY - 56, a.soleY + 8),
    GarmentType.bag => Rect.fromLTRB(
      mx(a.handCentre.dx) - 36,
      a.handCentre.dy - 40,
      mx(a.handCentre.dx) + 40,
      a.handCentre.dy + 60,
    ),
    GarmentType.watch => Rect.fromCenter(
      center: Offset((a.wristOuter.dx + a.wristInner.dx) / 2, a.wristY - 8),
      width: 34,
      height: 34,
    ),
    GarmentType.sunglasses => Rect.fromCenter(
      center: Offset(150, a.eyeY),
      width: 74,
      height: 32,
    ),
    GarmentType.cap => sym(104, 10, 92),
  };
}

extension on Anatomy {
  double get hipX => legOuterX(hipY);
}

// ---------------------------------------------------------------------------
// Accessories
// ---------------------------------------------------------------------------

/// A structured top-handle bag held in the right hand (the viewer's right).
void _bag(Canvas canvas, Anatomy a, Cloth c, Color skin) {
  final h = a.handCentre;
  final hx = mx(h.dx);
  final top = h.dy + 6;
  final w = 50.0;
  final ht = 40.0;
  final cx = hx + 4;
  final body = shape([
    k(cx - w / 2 + 4, top),
    k(cx + w / 2 - 4, top),
    v(cx + w / 2, top + ht * 0.6),
    k(cx + w / 2 - 1, top + ht),
    k(cx - w / 2 + 1, top + ht),
    v(cx - w / 2, top + ht * 0.6),
  ]);
  // Handle behind the hand.
  final handle = curve([
    v(cx - 14, top + 1),
    v(cx - 10, top - 20),
    v(cx + 2, top - 26),
    v(cx + 12, top - 20),
    v(cx + 14, top + 1),
  ]);
  canvas.drawPath(handle, stroke(darker(c.colour, 0.3), 4.2));
  canvas.drawPath(handle, stroke(c.colour, 2.8));
  canvas.drawPath(body.shift(const Offset(2, 3)), fill(alpha(shadowInk, 0.18)));
  paintCloth(canvas, body, c, sheen: 0.6);
  // Flap and clasp.
  final flap = shape([
    k(cx - w / 2 + 3.5, top),
    k(cx + w / 2 - 3.5, top),
    v(cx + w / 2 - 1, top + 14),
    k(cx + 4, top + 20),
    k(cx - 4, top + 20),
    v(cx - w / 2 + 1, top + 14),
  ]);
  paintCloth(
    canvas,
    flap,
    c.tinted(darker(c.colour, 0.06)),
    shade: 0.5,
    sheen: 0.6,
  );
  seam(canvas, c, flap.shift(const Offset(0, -1.4)), dashed: true);
  final clasp = Rect.fromCenter(
    center: Offset(cx, top + 19),
    width: 7,
    height: 5,
  );
  canvas.drawRRect(
    RRect.fromRectAndRadius(clasp, const Radius.circular(1.5)),
    fill(const Color(0xFFD4AF62)),
  );
  canvas.drawRRect(
    RRect.fromRectAndRadius(clasp, const Radius.circular(1.5)),
    stroke(const Color(0xFF8A6A30), 0.6),
  );
  // The fingers wrapped round the handle.
  final t = SkinTones(skin);
  final fingers = shape([
    k(hx - 7, h.dy - 6),
    v(hx + 7, h.dy - 7),
    v(hx + 8, h.dy + 2),
    v(hx, h.dy + 5),
    v(hx - 7.5, h.dy + 1),
  ]);
  canvas.drawPath(fingers, fill(t.base));
  canvas.drawPath(fingers, fill(alpha(t.shadow, 0.25)));
  canvas.drawPath(fingers, stroke(t.line, 0.9));
  for (final dx in [-3.0, 0.5, 4.0]) {
    canvas.drawLine(
      Offset(hx + dx, h.dy - 5),
      Offset(hx + dx, h.dy + 2),
      stroke(alpha(t.line, 0.4), 0.7),
    );
  }
}

/// A watch on the left wrist (the viewer's left).
void _watch(Canvas canvas, Anatomy a, Cloth c) {
  final y = a.wristY - 7;
  final o = Anatomy._xAt(a.armOuter, y);
  final i = Anatomy._xAt(a.armInner, y);
  final strap = shape([
    k(o - 0.8, y - 4.5),
    v((o + i) / 2, y - 3),
    k(i + 0.8, y - 4.5),
    k(i + 0.8, y + 4.5),
    v((o + i) / 2, y + 6),
    k(o - 0.8, y + 4.5),
  ]);
  paintCloth(canvas, strap, c, shade: 0.6, sheen: 0.4);
  final centre = Offset((o + i) / 2 - 0.5, y + 0.6);
  const steel = Color(0xFFC9CBCF);
  canvas.drawCircle(centre, 6.2, fill(steel));
  canvas.drawCircle(centre, 6.2, stroke(const Color(0xFF7D8084), 0.7));
  final dial = isLight(c.colour)
      ? const Color(0xFF1E2430)
      : const Color(0xFFF4F1EA);
  canvas.drawCircle(centre, 4.8, fill(dial));
  final hands = isLight(c.colour)
      ? const Color(0xFFF4F1EA)
      : const Color(0xFF1E1E1E);
  canvas.drawLine(centre, centre.translate(0, -3.4), stroke(hands, 0.7));
  canvas.drawLine(centre, centre.translate(2.4, 1), stroke(hands, 0.7));
  canvas.drawCircle(
    centre.translate(-1.6, -1.8),
    1.2,
    fill(alpha(const Color(0xFFFFFFFF), 0.4)),
  );
}

/// A baseball cap.
void _cap(Canvas canvas, Anatomy a, Cloth c) {
  final top = a.headTop - 18;
  final crown = symShape([
    v(150, top),
    v(127, top + 3),
    v(111, top + 18),
    v(106.5, top + 36),
    k(107, top + 44),
    v(128, top + 38),
    k(150, top + 37),
  ]);
  paintCloth(canvas, crown, c);
  // Panel seams and the button.
  for (final x in [134.0, mx(134)]) {
    canvas.drawPath(
      curve([
        v(150, top + 1),
        v(x, top + 14),
        v(x + (x < 150 ? -3 : 3), top + 38),
      ]),
      stroke(alpha(c.seam, 0.7), 0.8),
    );
  }
  canvas.drawCircle(Offset(150, top + 1.5), 2.6, fill(c.colour));
  canvas.drawCircle(Offset(150, top + 1.5), 2.6, stroke(c.line, 0.7));
  // The brim, curving towards the viewer, with its shadow on the forehead.
  final brim = symShape([
    v(150, top + 33),
    v(126, top + 36),
    k(107, top + 43),
    v(118, top + 52),
    v(134, top + 56),
    k(150, top + 57),
  ]);
  canvas.drawPath(
    symShape([
      k(150, top + 52),
      k(116, top + 50),
      v(128, top + 64),
      k(150, top + 66),
    ]),
    fill(alpha(shadowInk, 0.18)),
  );
  paintCloth(canvas, brim, c.tinted(darker(c.colour, 0.05)), shade: 0.7);
  seam(
    canvas,
    c,
    curve([
      v(112, top + 45),
      v(130, top + 51),
      v(150, top + 52.5),
      v(170, top + 51),
      v(188, top + 45),
    ]),
    dashed: true,
  );
}
