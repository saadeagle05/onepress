part of 'figure.dart';

const _lash = Color(0xFF231612);
const _eyeWhite = Color(0xFFF5F0EA);
const _gold = Color(0xFFD4AF62);
const _silver = Color(0xFFC9CBCF);

/// The head: ears, face and features. Drawn with the body.
void paintHead(Canvas canvas, Anatomy a, Color skin, Color hair) {
  final t = SkinTones(skin);

  // Ears, behind the face.
  for (final ear in [a.earPath, mirror(a.earPath)]) {
    canvas.drawPath(ear, fill(t.base));
    canvas.save();
    canvas.clipPath(ear);
    canvas.drawPath(ear, fill(alpha(t.shadow, 0.35)));
    canvas.restore();
    canvas.drawPath(ear, stroke(t.line, 1));
  }
  for (final flip in [false, true]) {
    final e = a.ear;
    canvas.drawPath(
      (flip ? mirror : (Path p) => p)(
        curve([
          v(e[0].x - 1.5, e[0].y + 2),
          v(e[2].x + 2.5, e[2].y + 1),
          v(e[3].x + 2.5, e[3].y),
          v(e[4].x + 1, e[4].y - 3),
        ]),
      ),
      stroke(alpha(t.line, 0.5), 0.9),
    );
  }

  // Face, softly shaded: lit from the front left.
  final head = a.headPath;
  canvas.drawPath(head, fill(t.base));
  canvas.save();
  canvas.clipPath(head);
  final hb = head.getBounds();
  shadeAcross(canvas, hb, strength: 0.75);
  // Forehead and cheekbone light.
  canvas.drawCircle(
    Offset(146, a.headTop + 24),
    20,
    radial(Offset(146, a.headTop + 24), 20, [
      alpha(t.light, 0.5),
      alpha(t.light, 0),
    ]),
  );
  // Jaw and under-cheekbone shadow, deeper on the right.
  for (final flip in [false, true]) {
    final x = flip ? mx(124) : 124.0;
    final c = Offset(x, a.chinY - 22);
    canvas.drawCircle(
      c,
      14,
      radial(c, 14, [alpha(t.shadow, flip ? 0.38 : 0.2), alpha(t.shadow, 0)]),
    );
  }
  // Blush.
  for (final flip in [false, true]) {
    final c = Offset(flip ? mx(131) : 131, a.eyeY + 14);
    canvas.drawCircle(
      c,
      10,
      radial(c, 10, [alpha(t.blush, a.isMan ? 0.12 : 0.32), alpha(t.blush, 0)]),
    );
  }
  canvas.restore();
  canvas.drawPath(head, stroke(t.line, 1.05));

  _eyes(canvas, a, t, hair);
  _nose(canvas, a, t);
  _mouth(canvas, a, t);
}

/// Where each eye sits.
(double, double) _eyeCentre(Anatomy a) =>
    (FigureCanvas.centreX - (a.isMan ? 14 : 13.5), a.eyeY);

/// The left eye's opening: inner corner, upper lid, outer corner, lower lid.
List<V> _eyeShape(Anatomy a, bool flip) {
  final (ex, ey) = _eyeCentre(a);
  final h = a.isMan ? 3.5 : 4.2;
  final lift = a.isMan ? 0.0 : 0.9;
  double x(double v) => flip ? mx(v) : v;
  return [
    k(x(ex + 7.4), ey + 0.9),
    v(x(ex + 3), ey - h * 0.86),
    v(x(ex - 2), ey - h),
    k(x(ex - 7.6), ey - lift),
    v(x(ex - 3), ey + h * 0.72),
    v(x(ex + 3), ey + h * 0.78),
  ];
}

void _eyes(Canvas canvas, Anatomy a, SkinTones t, Color hair) {
  final (ex0, ey) = _eyeCentre(a);
  final brow = mix(
    hair,
    const Color(0xFF3A2A20),
    isLight(hair) || hair.computeLuminance() > 0.3 ? 0.5 : 0.2,
  );

  for (final flip in [false, true]) {
    double x(double v) => flip ? mx(v) : v;
    final ex = ex0;
    final pts = _eyeShape(a, flip);
    final eye = shape(pts);

    // Lid colour (a soft warm shadow for her, barely there for him).
    final lid = Offset(x(ex - 0.5), ey - 4.5);
    canvas.drawOval(
      Rect.fromCenter(center: lid, width: 19, height: 9),
      Paint()
        ..shader = Gradient.radial(lid, 10, [
          alpha(
            a.isMan ? t.shadow : mix(t.shadow, const Color(0xFF8A5A4A), 0.4),
            a.isMan ? 0.18 : 0.4,
          ),
          alpha(t.shadow, 0),
        ]),
    );

    // White, iris, pupil, catchlight.
    canvas.drawPath(eye, fill(_eyeWhite));
    canvas.save();
    canvas.clipPath(eye);
    final ic = Offset(x(ex - 0.2), ey + 0.2);
    final ir = a.isMan ? 3.6 : 3.9;
    canvas.drawCircle(
      ic,
      ir,
      radial(
        ic,
        ir,
        [
          const Color(0xFF8A6440),
          const Color(0xFF5A3C22),
          const Color(0xFF2A1A10),
        ],
        [0, 0.65, 1],
      ),
    );
    canvas.drawCircle(ic, ir * 0.44, fill(const Color(0xFF120B08)));
    canvas.drawCircle(
      ic.translate(1.3, -1.4),
      a.isMan ? 0.95 : 1.1,
      fill(const Color(0xFFFFFFFF)),
    );
    canvas.drawCircle(
      ic.translate(-1.4, 1.3),
      0.5,
      fill(alpha(const Color(0xFFFFFFFF), 0.7)),
    );
    // The upper lid's shadow on the eyeball.
    final eb = eye.getBounds();
    canvas.drawRect(
      eb,
      vGradient(eb, [alpha(shadowInk, 0.35), alpha(shadowInk, 0)], [0, 0.45]),
    );
    canvas.restore();

    // Upper lash line, heavier for her, with a little flick.
    final upper = curve([pts[0], pts[1], pts[2], pts[3]]);
    canvas.drawPath(upper, stroke(_lash, a.isMan ? 1.25 : 1.7));
    if (!a.isMan) {
      canvas.drawPath(
        curve([
          v(pts[3].x + (flip ? -1.5 : 1.5), pts[3].y + 0.4),
          v(x(ex - 9.6), ey - 2.6),
        ]),
        stroke(_lash, 1.1),
      );
    }
    // Lower lash line, faint.
    canvas.drawPath(
      curve([pts[3], pts[4], pts[5], pts[0]]),
      stroke(alpha(_lash, 0.28), 0.7),
    );
    // Lid crease.
    canvas.drawPath(
      curve([
        v(x(ex + 6), ey - 5.2),
        v(x(ex - 1), ey - 7.3),
        v(x(ex - 7), ey - 5.0),
      ]),
      stroke(alpha(t.line, 0.38), 0.8),
    );

    // Brow.
    final browPts = a.isMan
        ? [
            k(x(ex + 9.5), ey - 9.2),
            v(x(ex + 9.8), ey - 12.6),
            v(x(ex - 1), ey - 13.8),
            k(x(ex - 11.5), ey - 11.4),
            v(x(ex - 1), ey - 11.0),
          ]
        : [
            k(x(ex + 8.2), ey - 9.6),
            v(x(ex + 8.6), ey - 11.8),
            v(x(ex - 1.5), ey - 14.4),
            k(x(ex - 10.5), ey - 11.2),
            v(x(ex - 1.8), ey - 12.6),
          ];
    final browPath = shape(browPts);
    canvas.drawPath(browPath, fill(alpha(brow, 0.92)));
    canvas.drawPath(browPath, stroke(alpha(brow, 0.5), 0.5));
  }
}

void _nose(Canvas canvas, Anatomy a, SkinTones t) {
  final ny = a.eyeY + (a.isMan ? 22 : 20);
  final w = a.isMan ? 6.2 : 5.3;
  // Shadow down the right of the bridge.
  canvas.drawPath(
    curve([v(153, a.eyeY + 2), v(154.2, ny - 9), v(155, ny - 4)]),
    stroke(alpha(t.shadow, 0.4), 1.6),
  );
  // Under the tip.
  canvas.drawOval(
    Rect.fromCenter(center: Offset(150, ny + 2.2), width: w * 2, height: 3),
    fill(alpha(t.deep, 0.22)),
  );
  // Nostrils and wings.
  canvas.drawPath(
    curve([
      v(150 - w, ny - 2.4),
      v(150 - w + 1.2, ny + 0.8),
      v(150, ny + 1.6),
      v(150 + w - 1.2, ny + 0.8),
      v(150 + w, ny - 2.4),
    ]),
    stroke(alpha(t.line, 0.55), 1),
  );
  for (final dx in [-2.6, 2.6]) {
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(150 + dx, ny + 0.6),
        width: 2.4,
        height: 1.2,
      ),
      fill(alpha(t.deep, 0.55)),
    );
  }
  // Light on the tip.
  canvas.drawCircle(Offset(149.4, ny - 3), 1.6, fill(alpha(t.light, 0.8)));
}

void _mouth(Canvas canvas, Anatomy a, SkinTones t) {
  final my = a.eyeY + (a.isMan ? 34.5 : 32);
  final w = a.isMan ? 7.4 : 8.0;
  final lip = mix(t.base, const Color(0xFFB0525A), a.isMan ? 0.18 : 0.55);
  final up = a.isMan ? 1.7 : 2.5;
  final down = a.isMan ? 3.2 : 4.3;

  // Philtrum shadow.
  canvas.drawOval(
    Rect.fromCenter(center: Offset(150, my - 5), width: 4, height: 5),
    fill(alpha(t.shadow, 0.16)),
  );

  final upper = shape([
    k(150 - w, my - 0.4),
    v(150 - 3.4, my - up),
    k(150, my - up * 0.62),
    v(150 + 3.4, my - up),
    k(150 + w, my - 0.4),
    v(150, my + 0.3),
  ]);
  final lower = shape([
    k(150 - w + 0.6, my - 0.2),
    v(150, my + 0.5),
    k(150 + w - 0.6, my - 0.2),
    v(150 + 3.6, my + down * 0.86),
    v(150, my + down),
    v(150 - 3.6, my + down * 0.86),
  ]);
  canvas.drawPath(lower, fill(lip));
  canvas.drawPath(upper, fill(darker(lip, 0.12)));
  // Shine on the lower lip.
  canvas.drawOval(
    Rect.fromCenter(
      center: Offset(149, my + down * 0.5),
      width: 5,
      height: 1.5,
    ),
    fill(alpha(const Color(0xFFFFFFFF), a.isMan ? 0.15 : 0.35)),
  );
  // The line between the lips, corners turned up a touch: a friendly look.
  canvas.drawPath(
    curve([
      v(150 - w - 0.6, my - 1.1),
      v(150 - 3, my + 0.3),
      v(150, my + 0.5),
      v(150 + 3, my + 0.3),
      v(150 + w + 0.6, my - 1.1),
    ]),
    stroke(alpha(t.deep, 0.75), 0.9),
  );
  if (!a.isMan) {
    canvas.drawPath(upper, stroke(alpha(darker(lip, 0.25), 0.5), 0.5));
  }
  // Shadow under the lower lip, light on the chin.
  canvas.drawOval(
    Rect.fromCenter(center: Offset(150, my + down + 3), width: 10, height: 3),
    fill(alpha(t.shadow, 0.2)),
  );
  canvas.drawOval(
    Rect.fromCenter(center: Offset(149, a.chinY - 6), width: 8, height: 4),
    fill(alpha(t.light, 0.35)),
  );
}

/// Closes the eyes by [closed] (0 open, 1 shut), for blinking.
void paintEyelids(Canvas canvas, Anatomy a, Color skin, double closed) {
  if (closed <= 0) return;
  final t = SkinTones(skin);
  for (final flip in [false, true]) {
    final pts = _eyeShape(a, flip);
    // The lid's edge moves from the upper lid to the lower one.
    final lower = [pts[3], pts[4], pts[5], pts[0]].reversed.toList();
    final upperPts = [pts[0], pts[1], pts[2], pts[3]];
    final edge = [
      for (var i = 0; i < 4; i++)
        V(
          upperPts[i].x + (lower[i].x - upperPts[i].x) * closed,
          upperPts[i].y + (lower[i].y - upperPts[i].y) * closed,
          corner: i == 0 || i == 3,
        ),
    ];
    final lid = shape([
      ...upperPts.map((p) => p.shift(0, -0.8)),
      ...edge.reversed,
    ]);
    canvas.drawPath(lid, fill(t.base));
    canvas.drawPath(lid, fill(alpha(t.shadow, 0.25)));
    canvas.drawPath(curve(edge), stroke(_lash, a.isMan ? 1.2 : 1.6));
  }
}

// ---------------------------------------------------------------------------
// Hair
// ---------------------------------------------------------------------------

class _HairTones {
  _HairTones(Color c)
    : base = c,
      dark = c.computeLuminance() < 0.02
          ? const Color(0xFF0B0B0C)
          : darker(c, 0.32),
      light = c.computeLuminance() < 0.02
          ? const Color(0xFF55555E)
          : lighter(c, 0.3),
      line = c.computeLuminance() < 0.02
          ? const Color(0xFF000000)
          : darker(c, 0.55);
  final Color base;
  final Color dark;
  final Color light;
  final Color line;
}

/// Fills [p] as hair: shaded, with strands along [strands] and an outline.
void _hairMass(
  Canvas canvas,
  Path p,
  _HairTones h, {
  List<List<V>> strands = const [],
  List<List<V>> shine = const [],
}) {
  canvas.drawPath(p, fill(h.base));
  canvas.save();
  canvas.clipPath(p);
  final b = p.getBounds();
  canvas.drawRect(
    b,
    hGradient(
      b,
      [
        alpha(h.dark, 0.55),
        alpha(h.dark, 0),
        alpha(h.dark, 0),
        alpha(h.dark, 0.6),
      ],
      [0, 0.35, 0.6, 1],
    ),
  );
  canvas.drawRect(
    b,
    vGradient(b, [alpha(h.dark, 0), alpha(h.dark, 0.35)], [0.5, 1]),
  );
  for (final s in strands) {
    canvas.drawPath(curve(s), stroke(alpha(h.dark, 0.55), 1.1));
  }
  for (final s in shine) {
    canvas.drawPath(curve(s), stroke(alpha(h.light, 0.75), 2.4));
    canvas.drawPath(curve(s), stroke(alpha(h.light, 0.35), 4.5));
  }
  canvas.restore();
  canvas.drawPath(p, stroke(h.line, 1));
}

/// Hair that falls behind the head and shoulders.
void paintHairBack(Canvas canvas, Anatomy a, HairStyle style, Color colour) {
  style = style.drawn;
  final h = _HairTones(colour);
  if (a.isMan) return;
  if (style == HairStyle.signature) {
    _hairMass(
      canvas,
      symShape([
        v(150, 31),
        v(124, 35),
        v(109, 54),
        v(104.5, 90),
        v(103, 128),
        v(100, 168),
        v(99, 205),
        v(102, 238),
        k(110, 260),
        v(124, 240),
        v(132, 200),
        k(150, 180),
      ]),
      h,
    );
  } else {
    _hairMass(
      canvas,
      symShape([
        v(150, 31),
        v(124, 35),
        v(109, 55),
        v(106.5, 90),
        v(108, 122),
        k(114, 138),
        v(132, 136),
        k(150, 134),
      ]),
      h,
    );
  }
}

/// Hair over the forehead and shoulders, in front of the clothes.
void paintHairFront(Canvas canvas, Anatomy a, HairStyle style, Color colour) {
  final h = _HairTones(colour);
  switch ((a.figure, style.drawn)) {
    case (ModelFigure.woman, HairStyle.signature):
      // Long, side part, the left side brought forward over the shoulder
      // in soft waves; the right side tucked behind.
      final left = shape([
        k(141, 32.5),
        v(126, 34.5),
        v(113, 45),
        v(106.5, 64),
        v(104, 92),
        v(104, 122),
        v(101.5, 150),
        v(99, 182),
        v(100.5, 212),
        v(98.5, 238),
        v(101, 258),
        k(105, 274),
        v(110, 264),
        k(115.5, 272),
        v(120, 254),
        v(123.5, 228),
        v(124.5, 196),
        v(123.5, 164),
        v(121.8, 136),
        v(120.6, 110),
        v(120.4, 90),
        v(122.4, 72),
        v(128, 58),
        v(135.5, 51),
        k(141, 47.5),
      ]);
      final right = shape([
        k(141, 32.5),
        v(158, 31),
        v(175, 37),
        v(189, 52),
        v(195, 77),
        v(196.5, 106),
        v(196, 134),
        v(193.5, 156),
        k(190, 168),
        v(185, 150),
        v(182, 126),
        v(180.6, 100),
        v(178.6, 75),
        v(171, 59),
        v(159, 50.5),
        v(148, 48.5),
        k(141, 47.5),
      ]);
      _hairMass(
        canvas,
        right,
        h,
        strands: [
          [v(150, 36), v(177, 47), v(189, 80), v(190, 130)],
          [v(162, 40), v(184, 62), v(189, 110), v(188, 155)],
          [v(170, 44), v(191, 80), v(194, 130)],
        ],
        shine: [
          [v(156, 37), v(173, 44), v(184, 60)],
        ],
      );
      _hairMass(
        canvas,
        left,
        h,
        strands: [
          [
            v(136, 38),
            v(117, 52),
            v(110, 90),
            v(109, 150),
            v(106, 200),
            v(109, 240),
            v(106, 268),
          ],
          [
            v(132, 46),
            v(119, 68),
            v(116, 120),
            v(117, 180),
            v(114, 230),
            v(116, 265),
          ],
          [v(128, 40), v(112, 62), v(107, 110), v(104, 170), v(105, 215)],
          [v(120, 120), v(121, 170), v(119, 220), v(121, 250)],
        ],
        shine: [
          [v(134, 37), v(120, 45), v(112, 60)],
          [v(108, 185), v(110, 205), v(106, 225)],
        ],
      );
      canvas.drawPath(
        curve([v(141, 33), v(141.3, 40), v(141, 47)]),
        stroke(h.line, 1.1),
      );
    case (ModelFigure.woman, HairStyle.alternate):
      // Chin-length bob, side part, ends turned under.
      final left = shape([
        k(141, 32.5),
        v(127, 35),
        v(114.5, 47),
        v(108.5, 67),
        v(106.5, 96),
        v(107.5, 118),
        v(111, 133),
        k(119.5, 139),
        v(122, 128),
        v(121, 108),
        v(120.4, 90),
        v(122.4, 72),
        v(128, 58),
        v(135.5, 51),
        k(141, 47.5),
      ]);
      final right = shape([
        k(141, 32.5),
        v(158, 31.5),
        v(175, 38),
        v(187.5, 53),
        v(192.5, 78),
        v(193.5, 106),
        v(191, 128),
        k(182, 139),
        v(179, 126),
        v(180, 102),
        v(178.6, 77),
        v(171, 59),
        v(159, 50.5),
        v(148, 48.5),
        k(141, 47.5),
      ]);
      for (final (p, strands, shine) in [
        (
          right,
          [
            [v(152, 36), v(178, 50), v(188, 88), v(186, 128)],
          ],
          [
            [v(158, 37), v(174, 44), v(184, 60)],
          ],
        ),
        (
          left,
          [
            [v(135, 38), v(117, 54), v(112, 96), v(114, 132)],
            [v(130, 47), v(119, 72), v(117, 110)],
          ],
          [
            [v(134, 37), v(120, 46), v(112, 64)],
          ],
        ),
      ]) {
        _hairMass(canvas, p, h, strands: strands, shine: shine);
      }
      canvas.drawPath(
        curve([v(141, 33), v(141.3, 40), v(141, 47)]),
        stroke(h.line, 1.1),
      );
    case (ModelFigure.man, HairStyle.signature):
      // Short textured crop, tapered at the sides.
      final crop = shape([
        v(150, 25),
        v(129, 27.5),
        v(118, 38),
        v(113.5, 56),
        v(114, 72),
        k(116.6, 81),
        v(118.4, 70),
        v(120.5, 59),
        v(128, 53.5),
        v(139, 51.2),
        v(150, 52.5),
        v(162, 51.2),
        v(172, 53.5),
        v(179.5, 59),
        v(181.6, 70),
        k(183.4, 81),
        v(186, 72),
        v(186.5, 56),
        v(182, 38),
        v(171, 27.5),
      ]);
      _hairMass(
        canvas,
        crop,
        h,
        strands: [
          for (var x = 126.0; x <= 174; x += 8)
            [v(x, 52), v(x + 3, 40), v(x + 6, 30)],
        ],
        shine: [
          [v(136, 32), v(152, 28.5), v(166, 31)],
        ],
      );
    case (ModelFigure.man, HairStyle.alternate):
      // Medium length, swept to the side, over the tops of the ears.
      final medium = shape([
        v(150, 19),
        v(127, 22),
        v(113, 35),
        v(108, 58),
        v(108.6, 82),
        v(110.5, 97),
        k(114, 104),
        v(116.2, 90),
        v(118, 73),
        v(121.5, 61),
        v(131, 52.5),
        v(146, 49.5),
        v(160, 51.5),
        v(172, 56.5),
        v(179.4, 67),
        v(181.6, 86),
        v(183.6, 98),
        k(186.2, 104),
        v(189.5, 95),
        v(191.6, 78),
        v(191, 55),
        v(185, 35),
        v(171, 23),
      ]);
      _hairMass(
        canvas,
        medium,
        h,
        strands: [
          [v(124, 58), v(140, 34), v(166, 26), v(186, 44)],
          [v(132, 52), v(150, 33), v(176, 34), v(188, 62)],
          [v(114, 92), v(112, 62), v(124, 36)],
          [v(186, 96), v(188, 70), v(180, 42)],
          [v(146, 50), v(162, 40), v(180, 48)],
        ],
        shine: [
          [v(132, 30), v(150, 25), v(168, 28)],
        ],
      );
    case (_, HairStyle.third || HairStyle.fourth):
      // Never reached: [HairStyle.drawn] maps these to the first two.
      break;
  }
}

/// A hijab framing the face, wrapped under the chin and draped over the
/// shoulders. Covers the hair and neck.
void paintHijab(Canvas canvas, Anatomy a, Color colour) {
  final base = colour;
  final dark = isDark(base) ? lighter(base, 0.1) : darker(base, 0.18);
  final line = outlineOf(base);

  final outer = symShape([
    v(150, 27),
    v(125, 30),
    v(108.5, 45),
    v(101, 70),
    v(99.5, 102),
    v(102.5, 130),
    v(106, 150),
    v(97, 166),
    v(87, 181),
    v(83.5, 202),
    v(88, 224),
    v(101, 240),
    v(122, 252),
    k(150, 257),
  ]);
  final opening = symShape([
    v(150, 46.5),
    v(132, 50.5),
    v(122.8, 63.5),
    v(120.4, 86),
    v(122, 104),
    v(127.8, 119.5),
    v(138.5, 129.5),
    k(150, 134),
  ]);
  // The face shows through the opening (even-odd fill: no path boolean
  // operations, which differ between renderers).
  final cloth = Path()
    ..fillType = PathFillType.evenOdd
    ..addPath(outer, Offset.zero)
    ..addPath(opening, Offset.zero);

  canvas.drawPath(cloth, fill(base));
  canvas.save();
  canvas.clipPath(cloth);
  final b = outer.getBounds();
  shadeAcross(canvas, b, strength: 1.1);
  // Shadow around the face where the fabric turns in.
  canvas.drawPath(opening, stroke(alpha(shadowInk, 0.25), 7));
  // Folds falling from the chin and over the shoulders.
  for (final f in [
    [v(122, 136), v(112, 170), v(98, 210)],
    [v(134, 142), v(126, 190), v(118, 240)],
    [v(178, 136), v(188, 170), v(202, 210)],
    [v(166, 142), v(174, 190), v(182, 240)],
    [v(150, 150), v(150, 200), v(150, 250)],
  ]) {
    canvas.drawPath(curve(f), stroke(alpha(dark, 0.6), 1.4));
    canvas.drawPath(
      curve([for (final p in f) p.shift(2.2, 0)]),
      stroke(alpha(lighter(base, 0.3), 0.25), 1.2),
    );
  }
  canvas.restore();

  // A soft wrap crossing the chest from the right shoulder.
  final wrap = shape([
    k(181, 125),
    v(172, 152),
    v(152, 186),
    v(128, 214),
    v(106, 234),
    k(99, 239),
    v(122, 250),
    v(148, 235),
    v(172, 206),
    v(188, 174),
    v(193, 146),
    k(189, 124),
  ]);
  canvas.drawPath(
    wrap.shift(const Offset(-1.5, 3)),
    fill(alpha(shadowInk, 0.16)),
  );
  canvas.drawPath(wrap, fill(base));
  canvas.save();
  canvas.clipPath(wrap);
  canvas.drawRect(
    wrap.getBounds(),
    hGradient(wrap.getBounds(), [
      alpha(shadowInk, 0.18),
      alpha(const Color(0xFFFFFFFF), 0.08),
      alpha(shadowInk, 0.22),
    ]),
  );
  canvas.drawPath(
    curve([v(184, 140), v(170, 180), v(140, 215), v(112, 238)]),
    stroke(alpha(dark, 0.55), 1.2),
  );
  canvas.restore();
  canvas.drawPath(wrap, stroke(line, 1));
  canvas.drawPath(outer, stroke(line, 1.05));
  // The inner cap along the forehead.
  canvas.drawPath(
    curve([v(124, 62), v(133, 51.5), v(150, 48), v(167, 51.5), v(176, 62)]),
    stroke(darker(base, 0.25), 3),
  );
  canvas.drawPath(opening, stroke(line, 1));
}

// ---------------------------------------------------------------------------
// Sunglasses and jewellery
// ---------------------------------------------------------------------------

/// Sunglasses over the eyes, with a [frame] colour.
void paintSunglasses(
  Canvas canvas,
  Anatomy a, {
  Color frame = const Color(0xFF1C1A1A),
}) {
  final (ex, ey) = _eyeCentre(a);
  for (final flip in [false, true]) {
    double x(double v) => flip ? mx(v) : v;
    final lens = shape([
      k(x(ex + 8.8), ey - 4.6),
      v(x(ex), ey - 5.6),
      k(x(ex - 10), ey - 5),
      v(x(ex - 9.6), ey + 2.5),
      v(x(ex - 3), ey + 7.4),
      v(x(ex + 5.5), ey + 6.4),
      v(x(ex + 9.4), ey + 1.5),
    ]);
    final b = lens.getBounds();
    canvas.drawPath(
      lens,
      vGradient(b, [
        alpha(mix(frame, const Color(0xFF151515), 0.6), 0.95),
        alpha(mix(frame, const Color(0xFF3A3A40), 0.5), 0.85),
      ]),
    );
    canvas.save();
    canvas.clipPath(lens);
    canvas.drawPath(
      curve([v(x(ex - 6), ey + 6), v(x(ex + 4), ey - 6)]),
      stroke(alpha(const Color(0xFFFFFFFF), 0.28), 2.4),
    );
    canvas.restore();
    canvas.drawPath(lens, stroke(frame, 1.7));
    // Arm back to the ear.
    canvas.drawPath(
      curve([v(x(ex - 10), ey - 3.6), v(x(a.face[3].x + 1), ey - 2)]),
      stroke(frame, 1.6),
    );
  }
  canvas.drawPath(
    curve([v(ex + 8.8, ey - 3.8), v(150, ey - 5.2), v(mx(ex + 8.8), ey - 3.8)]),
    stroke(frame, 1.5),
  );
}

/// A pendant necklace and a bracelet (earrings too, unless covered).
void paintJewellery(
  Canvas canvas,
  Anatomy a, {
  required bool hijab,
  required bool earsShow,
}) {
  final metal = a.isMan ? _silver : _gold;
  final shine = lighter(metal, 0.5);
  final nb = a.neckBase;

  if (!hijab) {
    // Necklace.
    final drop = a.isMan ? 34.0 : 28.0;
    canvas.drawPath(
      curve([
        v(nb.dx + 1, nb.dy - 2),
        v(nb.dx + 4, nb.dy + drop * 0.6),
        v(150, nb.dy + drop),
        v(mx(nb.dx + 4), nb.dy + drop * 0.6),
        v(mx(nb.dx + 1), nb.dy - 2),
      ]),
      stroke(metal, a.isMan ? 1.2 : 0.9),
    );
    if (!a.isMan) {
      final c = Offset(150, nb.dy + drop + 3.2);
      canvas.drawCircle(c, 2.6, fill(metal));
      canvas.drawCircle(c.translate(-0.8, -0.8), 0.9, fill(shine));
    }
  }
  if (earsShow && !hijab && !a.isMan) {
    for (final flip in [false, true]) {
      final e = a.ear[4];
      final c = Offset(flip ? mx(e.x - 1) : e.x - 1, e.y + 5);
      canvas.drawCircle(c, 3.2, stroke(metal, 1.2));
    }
  }
  // Bracelet on the right wrist (the viewer's right).
  final w1 = a.wristOuter;
  final w2 = a.wristInner;
  final band = shape([
    k(mx(w1.dx) + 0.6, w1.dy - 9),
    v(mx((w1.dx + w2.dx) / 2), w1.dy - 6.5),
    k(mx(w2.dx) - 0.6, w2.dy - 9),
    k(mx(w2.dx) - 0.6, w2.dy - 6),
    v(mx((w1.dx + w2.dx) / 2), w1.dy - 3.5),
    k(mx(w1.dx) + 0.6, w1.dy - 6),
  ]);
  canvas.drawPath(band, fill(metal));
  canvas.drawPath(band, stroke(darker(metal, 0.35), 0.6));
}
