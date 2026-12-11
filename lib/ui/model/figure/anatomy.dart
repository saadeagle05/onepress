part of 'figure.dart';

/// One figure's body, as landmarks on the left side of the canvas (the
/// right side mirrors it). About 8 heads tall, athletic: the woman slim with
/// a defined waist, the man broad through the shoulders and chest.
///
/// Garments are built from these landmarks, which is why every template
/// fits both figures.
class Anatomy {
  Anatomy._({
    required this.figure,
    required this.headTop,
    required this.chinY,
    required this.face,
    required this.ear,
    required this.eyeY,
    required this.neckTop,
    required this.neckBase,
    required this.shoulderLine,
    required this.torsoSide,
    required this.crotchY,
    required this.legOuter,
    required this.legInner,
    required this.ankleY,
    required this.soleY,
    required this.foot,
    required this.armOuter,
    required this.armInner,
    required this.hand,
    required this.waistY,
    required this.hipY,
    required this.kneeY,
    required this.bustY,
  });

  final ModelFigure figure;
  bool get isMan => figure == ModelFigure.man;

  // Head.
  final double headTop;
  final double chinY;

  /// The face's left half, top centre to chin.
  final List<V> face;
  final List<V> ear;
  final double eyeY;

  // Neck and shoulders.
  final Offset neckTop;
  final Offset neckBase;

  /// From the base of the neck out to the shoulder point.
  final List<Offset> shoulderLine;

  /// Down the side of the torso, from the shoulder point to the top of the
  /// thigh.
  final List<Offset> torsoSide;
  final double bustY;
  final double waistY;
  final double hipY;

  // Legs.
  final double crotchY;

  /// Outer edge of the left leg, hip to ankle.
  final List<Offset> legOuter;

  /// Inner edge of the left leg, crotch to ankle.
  final List<Offset> legInner;
  final double kneeY;
  final double ankleY;
  final double soleY;

  /// The left foot, outer ankle round to inner ankle.
  final List<V> foot;

  // Arms, hanging relaxed a little away from the body.
  /// Outer edge of the left arm, shoulder cap to wrist.
  final List<Offset> armOuter;

  /// Inner edge of the left arm, armpit to wrist.
  final List<Offset> armInner;

  /// The left hand, outer wrist round to inner wrist.
  final List<V> hand;

  Offset get shoulder => shoulderLine.last;
  Offset get armpit => armInner.first;
  Offset get wristOuter => armOuter.last;
  Offset get wristInner => armInner.last;
  double get wristY => armOuter.last.dy;
  double get handTipY => hand.map((p) => p.y).reduce(math.max);

  /// Middle of the left hand, where a bag handle sits.
  Offset get handCentre => Offset(
    (wristOuter.dx + wristInner.dx) / 2,
    wristY + (handTipY - wristY) * 0.45,
  );

  static Anatomy of(ModelFigure figure) =>
      figure == ModelFigure.man ? man : woman;

  static final woman = Anatomy._(
    figure: ModelFigure.woman,
    headTop: 40,
    chinY: 132,
    face: const [
      V(150, 40),
      V(129, 45),
      V(121, 61),
      V(119.5, 84),
      V(121, 103),
      V(127, 118),
      V(138, 128.5),
      V(150, 132),
    ],
    ear: const [
      V(121, 83),
      V(116, 80),
      V(114, 88),
      V(115.5, 99),
      V(119, 106),
      V(122, 104),
    ],
    eyeY: 88,
    neckTop: const Offset(139, 116),
    neckBase: const Offset(137.5, 146),
    shoulderLine: const [
      Offset(137.5, 146),
      Offset(124, 155),
      Offset(106, 163),
      Offset(92, 171.5),
    ],
    torsoSide: const [
      Offset(92, 171.5),
      Offset(96, 189),
      Offset(102.5, 212),
      Offset(104, 233),
      Offset(106.5, 256),
      Offset(112, 280),
      Offset(115, 293),
      Offset(112.5, 316),
      Offset(104.5, 338),
      Offset(98.5, 360),
      Offset(98.5, 382),
      Offset(100, 402),
    ],
    bustY: 233,
    waistY: 293,
    hipY: 360,
    crotchY: 394,
    legOuter: const [
      Offset(98.5, 360),
      Offset(98.5, 382),
      Offset(101, 420),
      Offset(106, 482),
      Offset(110.5, 548),
      Offset(108, 580),
      Offset(106.5, 610),
      Offset(111, 660),
      Offset(117.5, 724),
      Offset(119, 736),
    ],
    legInner: const [
      Offset(150, 394),
      Offset(145.5, 405),
      Offset(140, 440),
      Offset(136, 500),
      Offset(134, 548),
      Offset(137.5, 578),
      Offset(139, 610),
      Offset(137, 660),
      Offset(133.5, 724),
      Offset(133, 736),
    ],
    kneeY: 548,
    ankleY: 734,
    soleY: 772,
    foot: const [
      V(119, 736),
      V(117, 746),
      V(113.5, 757),
      V(112.5, 766),
      V(116, 771.5),
      V(124, 772.5),
      V(132, 771),
      V(137, 766),
      V(137, 754),
      V(133, 736),
    ],
    armOuter: const [
      Offset(89, 174),
      Offset(81, 195),
      Offset(77.5, 230),
      Offset(73.5, 268),
      Offset(71, 302),
      Offset(68.5, 340),
      Offset(66, 398),
    ],
    armInner: const [
      Offset(102.5, 212),
      Offset(99, 240),
      Offset(94.5, 270),
      Offset(91, 300),
      Offset(87, 340),
      Offset(80, 398),
    ],
    hand: const [
      V(66, 398),
      V(64.5, 412),
      V(64, 427),
      V(66, 441),
      V(70, 450),
      V(74.5, 453),
      V(78.5, 449),
      V(81, 438),
      V(82.5, 424),
      V(84, 415),
      V(82, 406),
      V(80, 398),
    ],
  );

  static final man = Anatomy._(
    figure: ModelFigure.man,
    headTop: 36,
    chinY: 134,
    face: const [
      V(150, 36),
      V(127.5, 41.5),
      V(118, 59),
      V(116.5, 84),
      V(118, 106),
      V(122.5, 121),
      V(134, 131.5),
      V(150, 134.5),
    ],
    ear: const [
      V(118, 83),
      V(112, 80),
      V(110, 89),
      V(111.5, 101),
      V(115.5, 108.5),
      V(119, 106),
    ],
    eyeY: 87,
    neckTop: const Offset(134.5, 118),
    neckBase: const Offset(132.5, 147),
    shoulderLine: const [
      Offset(132.5, 147),
      Offset(117, 156.5),
      Offset(95, 165.5),
      Offset(76.5, 176.5),
    ],
    torsoSide: const [
      Offset(76.5, 176.5),
      Offset(83, 196),
      Offset(92, 220),
      Offset(94.5, 243),
      Offset(97.5, 265),
      Offset(103, 287),
      Offset(106.5, 302),
      Offset(106, 322),
      Offset(103.5, 342),
      Offset(101.5, 362),
      Offset(102, 384),
      Offset(103, 402),
    ],
    bustY: 243,
    waistY: 302,
    hipY: 362,
    crotchY: 398,
    legOuter: const [
      Offset(101.5, 362),
      Offset(102, 384),
      Offset(104, 425),
      Offset(108, 488),
      Offset(111.5, 552),
      Offset(107.5, 585),
      Offset(105.5, 612),
      Offset(110, 662),
      Offset(116.5, 728),
      Offset(118, 740),
    ],
    legInner: const [
      Offset(150, 398),
      Offset(146.5, 409),
      Offset(141, 445),
      Offset(137.5, 505),
      Offset(136, 552),
      Offset(139, 580),
      Offset(141, 614),
      Offset(138.5, 662),
      Offset(134.5, 728),
      Offset(134.5, 740),
    ],
    kneeY: 552,
    ankleY: 738,
    soleY: 776,
    foot: const [
      V(118, 740),
      V(116, 750),
      V(111.5, 761),
      V(110.5, 771),
      V(115, 777),
      V(125, 778),
      V(135, 776.5),
      V(140, 770),
      V(139.5, 757),
      V(134.5, 740),
    ],
    armOuter: const [
      Offset(73.5, 180),
      Offset(64.5, 203),
      Offset(61, 240),
      Offset(59, 272),
      Offset(58, 306),
      Offset(56.5, 345),
      Offset(57, 406),
    ],
    armInner: const [
      Offset(92, 220),
      Offset(88, 248),
      Offset(85.5, 276),
      Offset(84, 306),
      Offset(80.5, 345),
      Offset(76, 406),
    ],
    hand: const [
      V(57, 406),
      V(55.5, 421),
      V(55, 437),
      V(57.5, 452),
      V(62, 462),
      V(67, 465.5),
      V(72, 461),
      V(76, 449),
      V(78, 434),
      V(79.5, 423),
      V(78, 413),
      V(76, 406),
    ],
  );

  // -------------------------------------------------------------------------
  // Measurements at any height
  // -------------------------------------------------------------------------

  static double _xAt(List<Offset> line, double y) {
    if (y <= line.first.dy) return line.first.dx;
    for (var i = 1; i < line.length; i++) {
      final a = line[i - 1];
      final b = line[i];
      if (y <= b.dy) {
        final t = (y - a.dy) / (b.dy - a.dy);
        return a.dx + (b.dx - a.dx) * t;
      }
    }
    return line.last.dx;
  }

  /// The left edge of the torso at height [y].
  double torsoX(double y) => _xAt(torsoSide, y);

  /// The outer edge of the left leg at [y].
  double legOuterX(double y) =>
      y < legOuter.first.dy ? torsoX(y) : _xAt(legOuter, y);

  /// The inner edge of the left leg at [y].
  double legInnerX(double y) => _xAt(legInner, y);

  /// The middle of the left leg at [y].
  double legMidX(double y) => (legOuterX(y) + legInnerX(y)) / 2;

  /// Outer and inner edge of the left arm at [t] (0 at the shoulder, 1 at
  /// the wrist).
  (Offset, Offset) armAt(double t) {
    Offset along(List<Offset> line) {
      final top = line.first.dy;
      final y = top + (line.last.dy - top) * t;
      return Offset(_xAt(line, y), y);
    }

    final outer = along(armOuter);
    final innerTop = armInner.first.dy;
    final innerY = innerTop + (armInner.last.dy - innerTop) * t;
    return (outer, Offset(_xAt(armInner, math.max(innerY, innerTop)), innerY));
  }

  /// The [t] where the arm reaches height [y] on its outer edge.
  double armTAt(double y) {
    final top = armOuter.first.dy;
    return ((y - top) / (armOuter.last.dy - top)).clamp(0.0, 1.0);
  }

  /// Width across the shoulders, edge to edge.
  double get shoulderWidth => (FigureCanvas.centreX - shoulder.dx) * 2;

  // -------------------------------------------------------------------------
  // Body parts as paths (left side; mirror for the right)
  // -------------------------------------------------------------------------

  late final Path headPath = symShape(face);
  late final Path earPath = shape(ear);

  /// Neck, shoulders, torso and both legs (without arms, hands or feet).
  late final Path trunkPath = symShape([
    k(150, neckTop.dy + 4),
    vo(neckTop),
    v(neckTop.dx - 0.6, (neckTop.dy + neckBase.dy) / 2),
    vo(neckBase),
    for (final p in shoulderLine.skip(1)) vo(p),
    for (final p in torsoSide.skip(1).where((p) => p.dy < legOuter.first.dy))
      vo(p),
    for (final p in legOuter) vo(p),
    for (final p in legInner.reversed.take(legInner.length - 1)) vo(p),
    k(150, crotchY),
  ]);

  /// The left leg alone, for shading.
  late final Path legPath = shape([
    for (final p in legOuter) vo(p),
    for (final p in legInner.reversed.take(legInner.length - 1)) vo(p),
    k(150, crotchY),
    k(150, legOuter.first.dy - 10),
    k(legOuter.first.dx, legOuter.first.dy - 10),
  ]);

  /// The torso alone (neck base to hips), for shading.
  late final Path torsoPath = symShape([
    k(150, neckBase.dy - 2),
    vo(neckBase),
    for (final p in shoulderLine.skip(1)) vo(p),
    for (final p in torsoSide.skip(1).where((p) => p.dy <= crotchY)) vo(p),
    k(150, crotchY),
  ]);

  late final Path neckPath = symShape([
    k(150, neckTop.dy - 6),
    vo(neckTop),
    v(neckTop.dx - 0.6, (neckTop.dy + neckBase.dy) / 2),
    vo(neckBase),
    k(150, neckBase.dy + 6),
  ]);

  /// The left arm, shoulder to wrist.
  late final Path armPath = shape([
    vo(armOuter.first.translate(3, -3)),
    for (final p in armOuter) vo(p),
    for (final p in armInner.reversed) vo(p),
    v(armpit.dx + 2, armpit.dy - 16),
  ]);

  late final Path handPath = shape(hand);
  late final Path footPath = shape(foot);

  /// Everything but the head, both sides, as one outline.
  late final Path silhouette = () {
    var p = trunkPath;
    for (final part in [armPath, handPath, footPath]) {
      p = union(p, union(part, mirror(part)));
    }
    return p;
  }();
}
