part of 'figure.dart';

/// The tones of one skin colour.
class SkinTones {
  SkinTones(this.base)
    : shadow = mix(base, const Color(0xFF5B2E22), 0.24),
      deep = mix(base, const Color(0xFF3E1F18), 0.42),
      light = mix(base, const Color(0xFFFFF4EC), 0.22),
      line = mix(base, const Color(0xFF2B1610), 0.58),
      blush = mix(base, const Color(0xFFD0605A), 0.45);

  final Color base;
  final Color shadow;
  final Color deep;
  final Color light;
  final Color line;
  final Color blush;
}

/// The body: skin, shading and anatomy lines, without the head.
void paintBody(Canvas canvas, Anatomy a, Color skin) {
  final t = SkinTones(skin);
  final body = a.silhouette;
  canvas.drawPath(body, fill(t.base));

  canvas.save();
  canvas.clipPath(body);

  // Arms: rounded, lit from the front left.
  for (final side in [false, true]) {
    final arm = side ? mirror(a.armPath) : a.armPath;
    final b = arm.getBounds();
    canvas.save();
    canvas.clipPath(arm);
    shadeAcross(canvas, b, strength: 1.2);
    // Shadow under the deltoid and at the elbow.
    final elbow = a.armAt(0.5);
    final ex = (elbow.$1.dx + elbow.$2.dx) / 2;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(side ? mx(ex) : ex, elbow.$1.dy),
        width: 16,
        height: 8,
      ),
      fill(alpha(t.shadow, 0.16)),
    );
    canvas.restore();
  }

  // Legs.
  for (final side in [false, true]) {
    final leg = side ? mirror(a.legPath) : a.legPath;
    canvas.save();
    canvas.clipPath(leg);
    final b = leg.getBounds();
    shadeAcross(canvas, b, strength: 1.1);
    // Shins catch the light; the inner calf and under the knee are shaded.
    final kx = a.legMidX(a.kneeY);
    final knee = Offset(side ? mx(kx) : kx, a.kneeY);
    canvas.drawOval(
      Rect.fromCenter(center: knee.translate(0, 14), width: 20, height: 12),
      fill(alpha(t.shadow, 0.22)),
    );
    canvas.drawOval(
      Rect.fromCenter(center: knee.translate(-1, -2), width: 10, height: 8),
      fill(alpha(t.light, 0.45)),
    );
    canvas.restore();
  }

  // Torso: rounded, darker at the sides.
  canvas.save();
  canvas.clipPath(a.torsoPath);
  shadeAcross(canvas, a.torsoPath.getBounds(), strength: 0.9);
  canvas.restore();

  // Neck in the jaw's shadow.
  canvas.save();
  canvas.clipPath(a.neckPath);
  final nb = a.neckPath.getBounds();
  canvas.drawRect(
    nb,
    vGradient(nb, [alpha(t.deep, 0.55), alpha(t.shadow, 0.0)], [0.1, 0.55]),
  );
  shadeAcross(canvas, nb, strength: 0.8);
  canvas.restore();

  // Feet and hands: slightly warmer, shaded at the edges.
  for (final part in [a.handPath, a.footPath]) {
    for (final p in [part, mirror(part)]) {
      canvas.save();
      canvas.clipPath(p);
      shadeAcross(canvas, p.getBounds(), strength: 0.9);
      canvas.restore();
    }
  }
  canvas.restore();

  _anatomyLines(canvas, a, t);
  canvas.drawPath(body, stroke(t.line, 1.05));
}

/// Collarbones, knees, ankles, fingers and toes: faint lines that give the
/// body its shape.
void _anatomyLines(Canvas canvas, Anatomy a, SkinTones t) {
  final soft = stroke(alpha(t.line, 0.35), 0.9);
  final faint = stroke(alpha(t.line, 0.22), 0.8);
  final nb = a.neckBase;

  for (final flip in [false, true]) {
    Path f(Path p) => flip ? mirror(p) : p;

    // Collarbone and the dip above it.
    canvas.drawPath(
      f(
        curve([
          v(nb.dx + 6, nb.dy + 10),
          v(nb.dx - 6, nb.dy + 13),
          v(nb.dx - 20, nb.dy + 15),
          v(a.shoulder.dx + 12, a.shoulder.dy - 1),
        ]),
      ),
      soft,
    );
    // Neck muscle.
    canvas.drawPath(
      f(
        curve([
          v(a.neckTop.dx + 3, a.neckTop.dy + 14),
          v(nb.dx + 6, nb.dy + 6),
        ]),
      ),
      faint,
    );
    // Shoulder: the deltoid's edge, stronger on the man.
    final d = a.armAt(0.2);
    canvas.drawPath(
      f(
        curve([
          v(a.armOuter.first.dx + 8, a.armOuter.first.dy + 6),
          v(d.$1.dx + 7, d.$1.dy + 2),
          v(d.$1.dx + 10, d.$1.dy + 12),
        ]),
      ),
      a.isMan ? soft : faint,
    );
    // Elbow crease.
    final e = a.armAt(0.5);
    canvas.drawPath(
      f(curve([v(e.$2.dx - 3, e.$2.dy - 1), v(e.$2.dx - 7, e.$2.dy + 1)])),
      faint,
    );
    // Knee.
    final kx = a.legMidX(a.kneeY);
    canvas.drawPath(
      f(
        curve([
          v(kx - 6, a.kneeY - 4),
          v(kx - 1, a.kneeY + 3),
          v(kx + 5, a.kneeY - 2),
        ]),
      ),
      faint,
    );
    canvas.drawPath(
      f(curve([v(kx - 5, a.kneeY + 14), v(kx + 4, a.kneeY + 15)])),
      faint,
    );
    // Calf muscle line.
    final cy = a.kneeY + 50;
    canvas.drawPath(
      f(
        curve([
          v(a.legInnerX(cy) - 3, cy - 12),
          v(a.legInnerX(cy) - 5, cy + 18),
        ]),
      ),
      faint,
    );
    // Ankle bones.
    canvas.drawCircle(
      Offset(
        flip ? mx(a.legInnerX(a.ankleY) - 3) : a.legInnerX(a.ankleY) - 3,
        a.ankleY - 2,
      ),
      1.6,
      fill(alpha(t.shadow, 0.5)),
    );

    // Fingers.
    final h = a.hand;
    final tip = h[5];
    for (final dx in [-3.0, 0.5, 4.0]) {
      canvas.drawPath(
        f(curve([v(tip.x + dx, tip.y - 14), v(tip.x + dx * 0.8, tip.y - 3)])),
        faint,
      );
    }
    // Toes.
    final toe = a.foot[5];
    for (final dx in [-3.0, 2.0, 7.0]) {
      canvas.drawPath(
        f(curve([v(toe.x + dx, toe.y - 7), v(toe.x + dx, toe.y - 1.5)])),
        faint,
      );
    }
    // Toenails, softly.
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(flip ? mx(toe.x + 7) : toe.x + 7, toe.y - 3),
        width: 4,
        height: 3,
      ),
      fill(alpha(t.light, 0.6)),
    );
  }

  // Sternum shadow between the collarbones.
  canvas.drawPath(curve([v(150, nb.dy + 12), v(150, nb.dy + 26)]), faint);
}
