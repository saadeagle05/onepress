import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/motion.dart';
import '../../app/theme.dart';
import '../../app/tokens.dart';
import '../../data/models/garment.dart';
import '../../l10n/l10n.dart';

/// One drawn piece of a showcase look. Decoration only: not a product, no
/// store or price (those come from the backend).
class _Piece {
  const _Piece(this.spec);
  final GarmentSpec spec;
}

/// A full outfit the login model cycles through.
class _Look {
  const _Look({
    required this.skin,
    required this.top,
    required this.bottom,
    required this.shoes,
  });

  final SkinTone skin;
  final _Piece top;
  final _Piece bottom;
  final _Piece shoes;

  List<_Piece> get pieces => [top, bottom, shoes];
}

const _looks = <_Look>[
  _Look(
    skin: SkinTone.medium,
    top: _Piece(GarmentSpec(GarmentType.shirt, Fabric.ecru)),
    bottom: _Piece(GarmentSpec(GarmentType.trousers, Fabric.denim)),
    shoes: _Piece(GarmentSpec(GarmentType.sneakers, Fabric.white)),
  ),
  _Look(
    skin: SkinTone.lightMedium,
    top: _Piece(GarmentSpec(GarmentType.sweater, Fabric.sage)),
    bottom: _Piece(GarmentSpec(GarmentType.midiSkirt, Fabric.stone)),
    shoes: _Piece(GarmentSpec(GarmentType.boots, Fabric.cocoa)),
  ),
  _Look(
    skin: SkinTone.deep,
    top: _Piece(GarmentSpec(GarmentType.tshirt, Fabric.terracotta)),
    bottom: _Piece(GarmentSpec(GarmentType.shorts, Fabric.sand)),
    shoes: _Piece(GarmentSpec(GarmentType.sneakers, Fabric.white)),
  ),
  _Look(
    skin: SkinTone.light,
    top: _Piece(GarmentSpec(GarmentType.sweater, Fabric.rust)),
    bottom: _Piece(GarmentSpec(GarmentType.trousers, Fabric.navy)),
    shoes: _Piece(GarmentSpec(GarmentType.boots, Fabric.black)),
  ),
];

/// The animated 2D model on the login panel, as decoration. It breathes
/// gently and changes into a new look every few seconds.
class LoginModel extends StatefulWidget {
  const LoginModel({
    super.key,
    this.interval = const Duration(milliseconds: 3200),
  });

  final Duration interval;

  @override
  State<LoginModel> createState() => _LoginModelState();
}

class _LoginModelState extends State<LoginModel> with TickerProviderStateMixin {
  late final AnimationController _swap = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
    value: 1,
  );
  late final CurvedAnimation _swapCurve = CurvedAnimation(
    parent: _swap,
    curve: OPMotion.enter,
  );
  late final AnimationController _breath = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3600),
  );

  int _from = 0;
  int _to = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(widget.interval, (_) => _next());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // With reduced motion the model stands still; looks still change, with a
    // plain crossfade.
    if (OPMotion.reduced(context)) {
      _breath.stop();
      _breath.value = 0;
    } else if (!_breath.isAnimating) {
      _breath.repeat();
    }
  }

  void _next() {
    if (!mounted) return;
    setState(() {
      _from = _to;
      _to = (_to + 1) % _looks.length;
    });
    _swap.forward(from: 0);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _swapCurve.dispose();
    _swap.dispose();
    _breath.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final op = context.op;
    final look = _looks[_to];

    final figure = AnimatedBuilder(
      animation: Listenable.merge([_swapCurve, _breath]),
      builder: (context, _) => CustomPaint(
        size: _ModelPainter.canvas,
        painter: _ModelPainter(
          from: _looks[_from],
          to: look,
          t: _swapCurve.value,
          breath: math.sin(_breath.value * 2 * math.pi),
          shadow: OPColors.charcoal.withValues(alpha: 0.28),
          hair: Fabric.black.color,
        ),
      ),
    );

    final stage = Stack(
      alignment: Alignment.center,
      children: [
        // Warm disc behind the model.
        FractionallySizedBox(
          widthFactor: 0.92,
          child: AspectRatio(
            aspectRatio: 1,
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: op.primary.withValues(alpha: 0.16),
              ),
            ),
          ),
        ),
        FittedBox(child: figure),
      ],
    );

    return Semantics(
      image: true,
      label: context.l10n.loginModelIllustration,
      excludeSemantics: true,
      child: stage,
    );
  }
}

/// Draws the model on a 200 × 440 canvas, blending from one look to the next
/// as [t] goes from 0 to 1. Colours lerp when a slot keeps its style; when the
/// style changes the old piece fades out while the new one fades in.
class _ModelPainter extends CustomPainter {
  _ModelPainter({
    required this.from,
    required this.to,
    required this.t,
    required this.breath,
    required this.shadow,
    required this.hair,
  });

  static const canvas = Size(200, 440);

  final _Look from;
  final _Look to;
  final double t;

  /// -1..1, a slow sine used for a gentle rise and fall.
  final double breath;
  final Color shadow;
  final Color hair;

  @override
  void paint(Canvas canvas, Size size) {
    // Ground shadow stays put while the body rises a little.
    final lift = breath * 2.5;
    canvas.drawOval(
      Rect.fromCenter(
        center: const Offset(100, 414),
        width: 116 - lift * 2,
        height: 14,
      ),
      Paint()..color = shadow,
    );

    canvas.save();
    canvas.translate(0, -lift);

    final skin = Color.lerp(from.skin.color, to.skin.color, t)!;
    _body(canvas, skin);

    _blend(canvas, from.bottom.spec, to.bottom.spec, _bottom);
    _blend(canvas, from.shoes.spec, to.shoes.spec, _shoes);
    _blend(canvas, from.top.spec, to.top.spec, (c, s) => _top(c, s, skin));

    _head(canvas, skin);
    canvas.restore();
  }

  void _blend(
    Canvas canvas,
    GarmentSpec a,
    GarmentSpec b,
    void Function(Canvas, GarmentSpec) draw,
  ) {
    if (a.type == b.type) {
      final colour = Color.lerp(a.colour.color, b.colour.color, t)!;
      draw(canvas, GarmentSpec(b.type, NamedColour('', colour)));
      return;
    }
    if (t < 1) _withOpacity(canvas, 1 - t, () => draw(canvas, a));
    if (t > 0) _withOpacity(canvas, t, () => draw(canvas, b));
  }

  void _withOpacity(Canvas canvas, double opacity, VoidCallback draw) {
    canvas.saveLayer(
      Offset.zero & _ModelPainter.canvas,
      Paint()..color = Color.fromRGBO(0, 0, 0, opacity.clamp(0.0, 1.0)),
    );
    draw();
    canvas.restore();
  }

  static Color _shade(Color c, [double amount = 0.16]) =>
      Color.lerp(c, OPColors.charcoal, amount)!;

  static Paint _fill(Color c) => Paint()
    ..color = c
    ..isAntiAlias = true;

  static Paint _stroke(Color c, double width) => Paint()
    ..color = c
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  // Shoulder and wrist points, shared by arms and sleeves.
  static const _lShoulder = Offset(66, 104);
  static const _rShoulder = Offset(134, 104);
  static const _lWrist = Offset(52, 244);
  static const _rWrist = Offset(148, 244);

  void _body(Canvas canvas, Color skin) {
    final limb = _stroke(skin, 15);
    canvas.drawLine(_lShoulder, _lWrist, limb);
    canvas.drawLine(_rShoulder, _rWrist, limb);
    canvas.drawCircle(_lWrist + const Offset(-1, 8), 8.5, _fill(skin));
    canvas.drawCircle(_rWrist + const Offset(1, 8), 8.5, _fill(skin));

    final leg = _stroke(skin, 19);
    canvas.drawLine(const Offset(88, 214), const Offset(87, 388), leg);
    canvas.drawLine(const Offset(112, 214), const Offset(113, 388), leg);

    // Neck.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(91, 66, 18, 36),
        const Radius.circular(6),
      ),
      _fill(_shade(skin, 0.06)),
    );
  }

  void _head(Canvas canvas, Color skin) {
    canvas.drawCircle(const Offset(100, 48), 25, _fill(skin));
    // Short hair: a cap over the top of the head and a soft fringe.
    final hairPath = Path()
      ..moveTo(74, 52)
      ..cubicTo(70, 22, 92, 14, 104, 16)
      ..cubicTo(122, 18, 132, 32, 126, 54)
      ..cubicTo(122, 40, 112, 34, 98, 36)
      ..cubicTo(88, 37, 80, 42, 74, 52)
      ..close();
    canvas.drawPath(hairPath, _fill(hair));
  }

  void _top(Canvas canvas, GarmentSpec spec, Color skin) {
    final c = spec.colour.color;
    final dark = _shade(c);

    // Sleeves follow the arms: long for shirts and knits, short for tees.
    final sleeveEnd = spec.type == GarmentType.tshirt ? 0.32 : 0.86;
    final sleeve = _stroke(c, 21);
    canvas.drawLine(
      _lShoulder,
      Offset.lerp(_lShoulder, _lWrist, sleeveEnd)!,
      sleeve,
    );
    canvas.drawLine(
      _rShoulder,
      Offset.lerp(_rShoulder, _rWrist, sleeveEnd)!,
      sleeve,
    );

    final torso = Path()
      ..moveTo(70, 94)
      ..quadraticBezierTo(100, 86, 130, 94)
      ..quadraticBezierTo(140, 98, 140, 112)
      ..lineTo(134, 222)
      ..quadraticBezierTo(100, 228, 66, 222)
      ..lineTo(60, 112)
      ..quadraticBezierTo(60, 98, 70, 94)
      ..close();
    canvas.drawPath(torso, _fill(c));

    switch (spec.type) {
      case GarmentType.shirt:
        // Open collar showing a little skin, and a button placket.
        final vee = Path()
          ..moveTo(91, 90)
          ..lineTo(100, 110)
          ..lineTo(109, 90)
          ..close();
        canvas.drawPath(vee, _fill(skin));
        final line = _stroke(dark, 2);
        canvas.drawLine(const Offset(100, 110), const Offset(100, 220), line);
        canvas.drawLine(const Offset(91, 90), const Offset(84, 104), line);
        canvas.drawLine(const Offset(109, 90), const Offset(116, 104), line);
        for (var y = 128.0; y < 220; y += 24) {
          canvas.drawCircle(Offset(103.5, y), 1.8, _fill(dark));
        }
      case GarmentType.tshirt:
        canvas.drawArc(
          const Rect.fromLTWH(89, 80, 22, 18),
          0,
          math.pi,
          false,
          _stroke(dark, 3),
        );
      case GarmentType.sweater:
        // Crew neck and ribbed hem and cuffs.
        canvas.drawArc(
          const Rect.fromLTWH(88, 78, 24, 20),
          0,
          math.pi,
          false,
          _stroke(dark, 5),
        );
        final rib = _stroke(dark, 1.4);
        for (var x = 70.0; x <= 130; x += 6) {
          canvas.drawLine(Offset(x, 212), Offset(x, 222), rib);
        }
        for (final (shoulder, wrist) in [
          (_lShoulder, _lWrist),
          (_rShoulder, _rWrist),
        ]) {
          canvas.drawLine(
            Offset.lerp(shoulder, wrist, 0.78)!,
            Offset.lerp(shoulder, wrist, 0.86)!,
            _stroke(dark, 21),
          );
        }
      default:
        break;
    }
  }

  void _bottom(Canvas canvas, GarmentSpec spec) {
    final c = spec.colour.color;
    final dark = _shade(c);

    switch (spec.type) {
      case GarmentType.midiSkirt:
        final skirt = Path()
          ..moveTo(72, 204)
          ..lineTo(128, 204)
          ..quadraticBezierTo(140, 250, 148, 300)
          ..quadraticBezierTo(100, 310, 52, 300)
          ..quadraticBezierTo(60, 250, 72, 204)
          ..close();
        canvas.drawPath(skirt, _fill(c));
        final fold = _stroke(dark, 1.5);
        canvas.drawLine(const Offset(88, 216), const Offset(80, 300), fold);
        canvas.drawLine(const Offset(112, 216), const Offset(120, 300), fold);
      case GarmentType.shorts:
      case GarmentType.trousers:
        final hem = spec.type == GarmentType.shorts ? 276.0 : 384.0;
        final legs = Path()
          ..moveTo(70, 204)
          ..lineTo(130, 204)
          ..lineTo(126, hem)
          ..lineTo(102, hem)
          ..lineTo(100, 252)
          ..lineTo(98, hem)
          ..lineTo(74, hem)
          ..close();
        canvas.drawPath(legs, _fill(c));
        canvas.drawLine(
          const Offset(100, 222),
          const Offset(100, 250),
          _stroke(dark, 1.5),
        );
      default:
        break;
    }
    // Waistband.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(70, 200, 60, 10),
        const Radius.circular(3),
      ),
      _fill(dark),
    );
  }

  void _shoes(Canvas canvas, GarmentSpec spec) {
    final c = spec.colour.color;
    final sole = _shade(c, 0.3);
    final boots = spec.type == GarmentType.boots;

    for (final (x, toe) in [(87.0, -9.0), (113.0, 9.0)]) {
      if (boots) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x - 11, 352, 22, 40),
            const Radius.circular(6),
          ),
          _fill(c),
        );
      }
      final foot = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(x + toe * 0.6, 392),
          width: 34,
          height: 16,
        ),
        const Radius.circular(8),
      );
      canvas.drawRRect(foot, _fill(c));
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(x + toe * 0.6, 399),
            width: 35,
            height: 4,
          ),
          const Radius.circular(2),
        ),
        _fill(sole),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ModelPainter old) =>
      old.t != t ||
      old.breath != breath ||
      old.from != from ||
      old.to != to ||
      old.shadow != shadow;
}
