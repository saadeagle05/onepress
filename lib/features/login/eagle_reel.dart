import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../app/theme.dart';
import '../../app/tokens.dart';
import '../../l10n/l10n.dart';
import 'world_outline.dart';

/// The Türkiye shop's sign-in panel: a golden eagle (the OnePress mark)
/// laps Türkiye, then flies to Europe, America, Africa and China, picks up a
/// shopping bag at each and brings them home. Drawn in code (no video
/// file), so it is sharp at any size and costs nothing to download.
///
/// The whole film is a function of time: the camera, the eagle and the
/// trails are computed from the clock, so it loops without state.
class EagleReel extends StatefulWidget {
  const EagleReel({super.key});

  /// How long each stop stays on screen.
  static const sceneSeconds = 6.5;

  @override
  State<EagleReel> createState() => _EagleReelState();
}

/// Where the film is: home, one of the four shopping stops, or the flight
/// home across the whole map.
enum _Stop { turkey, europe, america, africa, china, world }

extension on _Stop {
  String title(AppLocalizations l) => switch (this) {
    _Stop.turkey => l.eagleTurkeyTitle,
    _Stop.europe => l.eagleEuropeTitle,
    _Stop.america => l.eagleAmericaTitle,
    _Stop.africa => l.eagleAfricaTitle,
    _Stop.china => l.eagleChinaTitle,
    _Stop.world => l.eagleWorldTitle,
  };

  String body(AppLocalizations l) => switch (this) {
    _Stop.turkey => l.eagleTurkeyBody,
    _Stop.europe => l.eagleEuropeBody,
    _Stop.america => l.eagleAmericaBody,
    _Stop.africa => l.eagleAfricaBody,
    _Stop.china => l.eagleChinaBody,
    _Stop.world => l.eagleWorldBody,
  };

  IconData get icon => switch (this) {
    _Stop.turkey => Icons.home_rounded,
    _Stop.europe => Icons.checkroom_rounded,
    _Stop.america => Icons.shopping_cart_rounded,
    _Stop.africa => Icons.storefront_rounded,
    _Stop.china => Icons.local_mall_rounded,
    _Stop.world => Icons.public_rounded,
  };
}

class _EagleReelState extends State<EagleReel>
    with SingleTickerProviderStateMixin {
  // Start with the camera already settled on Türkiye.
  final _time = ValueNotifier<double>(_Film.glide);
  late final Ticker _ticker = createTicker(_tick);
  int _scene = 0;

  void _tick(Duration elapsed) {
    final t = _Film.glide + elapsed.inMicroseconds / 1e6;
    final scene = _Film.sceneAt(t);
    if (scene != _scene) setState(() => _scene = scene);
    _time.value = t;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_ticker.isActive) _ticker.start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final motion = !MediaQuery.disableAnimationsOf(context);
    final stop = _Stop.values[_scene];
    return ClipRRect(
      borderRadius: OPRadius.panelAll,
      child: Stack(
        fit: StackFit.expand,
        children: [
          RepaintBoundary(
            child: CustomPaint(
              painter: _FilmPainter(
                time: _time,
                motion: motion,
                labels: [for (final s in _Stop.values) _upper(s.title(l))],
                labelStyle: context.text.labelSmall!,
              ),
            ),
          ),
          // Which stop of the loop this is: "02 / 05".
          PositionedDirectional(
            top: OPSpace.md,
            end: OPSpace.md,
            child: Text(
              '${(_scene + 1).toString().padLeft(2, '0')} / '
              '${_Stop.values.length.toString().padLeft(2, '0')}',
              style: context.text.labelSmall!.copyWith(
                color: Colors.white.withValues(alpha: 0.7),
                letterSpacing: 2,
                fontFeatures: const [ui.FontFeature.tabularFigures()],
              ),
            ),
          ),
          PositionedDirectional(
            start: OPSpace.md,
            end: OPSpace.md,
            bottom: OPSpace.md,
            child: AnimatedSwitcher(
              // One caption leaves before the next arrives.
              duration: const Duration(milliseconds: 1000),
              transitionBuilder: (child, a) {
                final half = CurvedAnimation(
                  parent: a,
                  curve: const Interval(0.5, 1, curve: Curves.easeOutCubic),
                );
                return FadeTransition(
                  opacity: half,
                  child: SlideTransition(
                    position: Tween(
                      begin: const Offset(0, 0.2),
                      end: Offset.zero,
                    ).animate(half),
                    child: child,
                  ),
                );
              },
              layoutBuilder: (current, previous) => Stack(
                alignment: Alignment.bottomCenter,
                children: [...previous, ?current],
              ),
              child: _Caption(key: ValueKey(stop), stop: stop),
            ),
          ),
        ],
      ),
    );
  }
}

/// Capitals for the map labels. Dart's own toUpperCase turns "i" into "I",
/// but Türkiye is written TÜRKİYE, and so is every Turkish word.
String _upper(String text) {
  final turkish = RegExp('[ığşİ]').hasMatch(text) || text.contains('Türk');
  return (turkish ? text.replaceAll('i', 'İ').replaceAll('ı', 'I') : text)
      .toUpperCase();
}

const _gold = Color(0xFFD4A548);
const _goldBright = Color(0xFFF3CF7A);
const _sea = Color(0xFF0B2B4C);

class _Caption extends StatelessWidget {
  const _Caption({super.key, required this.stop});
  final _Stop stop;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final text = context.text;
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withValues(alpha: 0.14),
                Colors.white.withValues(alpha: 0.05),
              ],
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(OPSpace.md),
            child: Row(
              children: [
                SizedBox(
                  width: 48,
                  height: 48,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF1C5C8F), _sea],
                      ),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: _gold.withValues(alpha: 0.6)),
                    ),
                    child: Icon(stop.icon, color: _gold),
                  ),
                ),
                const SizedBox(width: OPSpace.md),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(width: 22, height: 2, color: _gold),
                      const SizedBox(height: 6),
                      Text(
                        stop.title(l),
                        style: text.headlineSmall!.copyWith(
                          color: Colors.white,
                          height: 1.1,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        stop.body(l),
                        style: text.bodyMedium!.copyWith(
                          color: Colors.white.withValues(alpha: 0.78),
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// The film: everything as a function of time.
//
// Map units: x = longitude × 0.8 (so shapes near 40°N look right),
// y = −latitude (screen y grows downwards).
// ---------------------------------------------------------------------------

const _kx = 0.8;
Offset _ll(double lon, double lat) => Offset(lon * _kx, -lat);

/// A camera: the map point at the centre of the panel, and how many map
/// units fit across the panel's width.
class _Cam {
  const _Cam(this.centre, this.span);
  final Offset centre;
  final double span;
}

/// Where the eagle is, which way it faces, and what its wings are doing.
class _Bird {
  const _Bird(this.at, this.heading, this.flap, this.turn);
  final Offset at;

  /// Radians, screen sense (0 = east, π/2 = south).
  final double heading;

  /// 0 = gliding on spread wings, 1 = full wingbeats.
  final double flap;

  /// −1…1: banking left or right.
  final double turn;
}

abstract final class _Film {
  static const scene = EagleReel.sceneSeconds;

  /// Türkiye, the four shopping stops, and the flight home.
  static const scenes = 6;

  /// The last scene: home again, over the whole map.
  static const last = scenes - 1;
  static const loop = scene * scenes;

  /// How long the camera takes to travel to the next stop.
  static const glide = 3.0;

  // Where the eagle goes at each stop.
  static final List<Offset> places = [
    _ll(32.9, 39.6), // Türkiye: Ankara
    _ll(7.5, 48.6), // Europe
    _ll(-96.0, 38.8), // America
    _ll(24.0, 3.0), // Africa
    _ll(108.0, 33.8), // China
    _ll(32.9, 39.6), // home again
  ];

  // Where the camera looks at each stop.
  static final List<_Cam> cameras = [
    _Cam(_ll(35.2, 39.0), 27 * _kx),
    _Cam(_ll(11.0, 49.5), 60 * _kx),
    _Cam(_ll(-96.0, 41.0), 82 * _kx),
    _Cam(_ll(19.0, 3.0), 108 * _kx),
    _Cam(_ll(106.0, 35.5), 76 * _kx),
    _Cam(_ll(6.0, 23.0), 262 * _kx),
  ];

  static int sceneAt(double t) => (t % loop) ~/ scene;

  static double _ease(double x) =>
      Curves.easeInOutCubic.transform(x.clamp(0.0, 1.0));

  /// How long the flight into scene [i] lasts: longer for longer hops.
  static double flightSeconds(int i) {
    if (i == 0) return 0;
    final d = (places[i] - places[i - 1]).distance;
    return (2.6 + d / 70).clamp(2.6, 4.6);
  }

  /// The curved way from the last stop to stop [i] (bulging north, like a
  /// great-circle route), at [u] from 0 to 1.
  static Offset leg(int i, double u) {
    final a = places[i - 1], b = places[i];
    final d = b - a;
    final mid = (a + b) / 2;
    // Perpendicular, pointing north (negative y).
    var n = Offset(d.dy, -d.dx);
    if (n.dy > 0) n = -n;
    final len = n.distance;
    final c = len == 0 ? mid : mid + n / len * (d.distance * 0.16);
    final v = 1 - u;
    return a * (v * v) + c * (2 * v * u) + b * (u * u);
  }

  /// The eagle's position at time [t], in map units.
  static Offset eagleAt(double t, {required bool motion}) {
    final i = sceneAt(t);
    final s = (t % loop) - i * scene;
    final home = places[i];
    if (!motion) return home;
    if (i == 0) {
      // A figure of eight over the whole of Türkiye, through Ankara.
      final a = 2 * math.pi * (s / scene);
      return home + Offset(7.6 * _kx * math.sin(a), 1.9 * math.sin(2 * a));
    }
    final f = flightSeconds(i);
    if (s < f) return leg(i, _ease(s / f));
    // Soar in a circle that leaves from, and comes back to, the stop.
    final r = cameras[i].span * (i == last ? 0.045 : 0.085);
    final a = 2 * math.pi * ((s - f) / (scene - f));
    // Circle centre sits behind the arrival direction so the turn is smooth.
    final d = places[i] - places[i - 1];
    final dir = d / d.distance;
    final side = Offset(-dir.dy, dir.dx);
    final centre = home + side * r;
    return centre + (-side * math.cos(a) + dir * math.sin(a)) * r;
  }

  static _Bird bird(double t, {required bool motion}) {
    final at = eagleAt(t, motion: motion);
    if (!motion) return _Bird(at, -0.5, 0, 0);
    Offset vel(double tt) =>
        eagleAt(tt, motion: true) - eagleAt(tt - 0.12, motion: true);
    final v = vel(t), before = vel(t - 0.25);
    final heading = math.atan2(v.dy, v.dx);
    var turn = heading - math.atan2(before.dy, before.dx);
    while (turn > math.pi) {
      turn -= 2 * math.pi;
    }
    while (turn < -math.pi) {
      turn += 2 * math.pi;
    }
    final i = sceneAt(t);
    final s = (t % loop) - i * scene;
    final f = flightSeconds(i);
    // Beat hard on take-off and across the sea, then glide in and soar.
    var flap = 0.12;
    if (i > 0 && s < f) {
      final u = s / f;
      flap = u < 0.7 ? 1.0 : ui.lerpDouble(1.0, 0.12, (u - 0.7) / 0.3)!;
      if (u < 0.08) flap = ui.lerpDouble(0.12, 1.0, u / 0.08)!;
    }
    return _Bird(at, heading, flap, (turn * 2.2).clamp(-1.0, 1.0));
  }

  static _Cam camera(double t, {required bool motion}) {
    final i = sceneAt(t);
    final s = (t % loop) - i * scene;
    final a = cameras[(i + last) % scenes], b = cameras[i];
    final g = motion ? _ease(s / glide) : 1.0;
    final base = math.exp(
      ui.lerpDouble(math.log(a.span), math.log(b.span), g)!,
    );
    // Pull back mid-way so both ends of the trip are in view.
    final need = (b.centre - a.centre).distance * 1.25;
    final span = base + math.max(0, need - base) * math.sin(math.pi * g);
    // A slow push-in while the scene plays.
    final drift = motion ? 1 - 0.05 * (s / scene) : 1.0;
    return _Cam(Offset.lerp(a.centre, b.centre, g)!, span * drift);
  }

  /// How many bags the eagle is carrying.
  static int bags(double t) {
    final i = sceneAt(t);
    final s = (t % loop) - i * scene;
    if (i == 0) return 0;
    final arrived = s >= flightSeconds(i);
    if (i == last) return arrived ? 0 : last - 1;
    return arrived ? i : i - 1;
  }
}

/// Map units across the panel in the Türkiye scene: the closest zoom.
final double cameras0Span = _Film.cameras[0].span;

/// The world's land as one path in map units, built once.
final ui.Path _landPath = _ringsPath(worldLand);
final ui.Path _turkeyPath = _ringsPath(turkeyRings);

ui.Path _ringsPath(List<List<double>> rings) {
  final path = ui.Path();
  for (final ring in rings) {
    path.addPolygon([
      for (var i = 0; i + 1 < ring.length; i += 2) _ll(ring[i], ring[i + 1]),
    ], true);
  }
  // A ring inside a ring (the Black Sea, the Caspian) is water.
  path.fillType = ui.PathFillType.evenOdd;
  return path;
}

class _FilmPainter extends CustomPainter {
  _FilmPainter({
    required this.time,
    required this.motion,
    required this.labels,
    required this.labelStyle,
  }) : super(repaint: time);

  final ValueNotifier<double> time;

  /// False when the shopper asked for less motion: the film becomes a set
  /// of still views, one per stop.
  final bool motion;

  /// Place names, in [_Stop] order.
  final List<String> labels;
  final TextStyle labelStyle;

  @override
  void paint(Canvas canvas, Size size) {
    final t = time.value;
    final scene = _Film.sceneAt(t);
    final s = (t % _Film.loop) - scene * _Film.scene;
    final cam = _Film.camera(t, motion: motion);
    final rect = Offset.zero & size;

    // Never zoom out past the poles: on a tall panel, crop the sides.
    final k = math.max(size.width / cam.span, size.height / 180);
    // The caption covers the bottom of the panel, and more of a short one.
    final centre = Offset(
      size.width / 2,
      size.height * (size.height < 380 ? 0.35 : 0.44),
    );
    Offset at(Offset m) => centre + (m - cam.centre) * k;

    // Deep sea, lighter where the camera looks.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF0F3B66), _sea, Color(0xFF061527)],
        ).createShader(rect),
    );
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0, -0.12),
          radius: 0.85,
          colors: [
            const Color(0xFF1C5C8F).withValues(alpha: 0.55),
            const Color(0xFF1C5C8F).withValues(alpha: 0),
          ],
        ).createShader(rect),
    );
    _graticule(canvas, size, cam, k, centre);

    // Land, drawn in map units under the camera's transform.
    canvas.save();
    canvas.translate(centre.dx, centre.dy);
    canvas.scale(k);
    canvas.translate(-cam.centre.dx, -cam.centre.dy);
    canvas.drawPath(
      _landPath,
      Paint()
        ..color = const Color(0xFF4FB3D9).withValues(alpha: 0.16)
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = 7 / k,
    );
    canvas.drawPath(_landPath, Paint()..color = const Color(0xFF1E4C73));
    canvas.drawPath(
      _landPath,
      Paint()
        ..color = const Color(0xFF8CCBEA).withValues(alpha: 0.45)
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = 0.9 / k,
    );
    // Türkiye: home, in gold. Brightest in its own scene.
    final homeGlow = switch (scene) {
      0 => 1.0,
      _Film.last =>
        0.55 +
            0.45 *
                ((s - _Film.flightSeconds(_Film.last)) / 1.2).clamp(0.0, 1.0),
      _ => 0.55,
    };
    canvas.drawPath(
      _turkeyPath,
      Paint()
        ..color = _gold.withValues(alpha: 0.30 * homeGlow)
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = 9 / k
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 5 / k),
    );
    canvas.drawPath(
      _turkeyPath,
      Paint()
        ..shader = ui.Gradient.linear(_ll(26, 42), _ll(45, 36), [
          Color.lerp(const Color(0xFF1E4C73), _goldBright, 0.72)!,
          Color.lerp(const Color(0xFF1E4C73), _gold, 0.58)!,
        ]),
    );
    canvas.drawPath(
      _turkeyPath,
      Paint()
        ..color = _goldBright.withValues(alpha: 0.6 + 0.4 * homeGlow)
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = 1.4 / k,
    );
    canvas.restore();

    _placeNames(canvas, at, k / (size.width / cameras0Span), scene, s);
    _trails(canvas, at, scene, s);
    _markers(canvas, at, t, scene, s);
    _clouds(canvas, size, cam, k, centre, t);

    final bird = _Film.bird(t, motion: motion);
    // The higher the camera, the smaller the eagle.
    final zoom = k / (size.width / cameras0Span);
    final wingspan =
        (size.shortestSide * 0.36).clamp(96.0, 220.0) *
        math.pow(zoom, 0.2).clamp(0.64, 1.0);
    _eagle(canvas, at(bird.at), wingspan, bird, motion ? t : 0, _Film.bags(t));

    // A soft vignette pulls the eye to the middle.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          radius: 0.95,
          colors: [
            Colors.black.withValues(alpha: 0),
            Colors.black.withValues(alpha: 0.38),
          ],
          stops: const [0.62, 1],
        ).createShader(rect),
    );
  }

  void _graticule(Canvas canvas, Size size, _Cam cam, double k, Offset centre) {
    final across = size.width / k / _kx; // degrees of longitude in view
    final step = across < 45
        ? 5.0
        : across < 130
        ? 10.0
        : 30.0;
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.05)
      ..strokeWidth = 1;
    final lon0 = (cam.centre.dx - centre.dx / k) / _kx;
    final lon1 = (cam.centre.dx + (size.width - centre.dx) / k) / _kx;
    for (var lon = (lon0 / step).floor() * step; lon <= lon1; lon += step) {
      final x = centre.dx + (lon * _kx - cam.centre.dx) * k;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    final lat0 = -(cam.centre.dy + (size.height - centre.dy) / k);
    final lat1 = -(cam.centre.dy - centre.dy / k);
    for (var lat = (lat0 / step).floor() * step; lat <= lat1; lat += step) {
      final y = centre.dy + (-lat - cam.centre.dy) * k;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  void _text(
    Canvas canvas,
    String text,
    Offset centre, {
    required double size,
    required Color color,
    double spacing = 3,
    FontWeight weight = FontWeight.w700,
    bool shadow = true,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: labelStyle.copyWith(
          fontSize: size,
          color: color,
          letterSpacing: spacing,
          fontWeight: weight,
          shadows: shadow
              ? const [Shadow(color: Colors.black54, blurRadius: 6)]
              : null,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(
      canvas,
      centre - Offset(painter.width / 2, painter.height / 2),
    );
  }

  void _placeNames(
    Canvas canvas,
    Offset Function(Offset) at,
    double k,
    int scene,
    double s,
  ) {
    // "TÜRKİYE" across the country when the camera is close enough.
    // [k] is the zoom, where 1 is the Türkiye scene's own.
    final close = ((k - 0.55) / 0.3).clamp(0.0, 1.0);
    if (close > 0) {
      _text(
        canvas,
        labels[0],
        at(_ll(35.3, 38.6)),
        size: 26 * k.clamp(0.6, 1.1),
        color: const Color(0xFF10263C).withValues(alpha: 0.9 * close),
        spacing: 13 * k.clamp(0.6, 1.1),
        shadow: false,
      );
    }
    // The shopping stops, named under their markers.
    for (var i = 1; i < _Film.last; i++) {
      _text(
        canvas,
        labels[i],
        at(_Film.places[i]) + const Offset(0, 26),
        size: 10.5,
        color: Colors.white.withValues(alpha: 0.72),
      );
    }
  }

  void _trails(Canvas canvas, Offset Function(Offset) at, int scene, double s) {
    if (scene == 0 && s > 2) return;
    final fade = scene == 0 ? 1 - s / 2 : 1.0;
    for (var i = 1; i <= _Film.last; i++) {
      double upTo;
      if (scene == 0 || i < scene) {
        upTo = 1;
      } else if (i == scene) {
        upTo = motion ? _Film._ease(s / _Film.flightSeconds(i)) : 1;
      } else {
        continue;
      }
      final path = Path();
      const steps = 48;
      for (var j = 0; j <= steps; j++) {
        final p = at(_Film.leg(i, upTo * j / steps));
        j == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = _gold.withValues(alpha: 0.22 * fade)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 6
          ..strokeCap = StrokeCap.round
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      );
      canvas.drawPath(
        path,
        Paint()
          ..color = _goldBright.withValues(alpha: 0.75 * fade)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  void _markers(
    Canvas canvas,
    Offset Function(Offset) at,
    double t,
    int scene,
    double s,
  ) {
    final beat = motion ? (t * 0.9) % 1 : 0.4;
    for (var i = 1; i < _Film.last; i++) {
      final p = at(_Film.places[i]);
      final f = _Film.flightSeconds(i);
      final collected = scene > i || (scene == i && s >= f) || !motion;
      final since = scene == i ? s - f : double.infinity;
      if (!collected || scene == 0) {
        // Waiting: a ring that breathes out.
        canvas.drawCircle(
          p,
          9 + 16 * beat,
          Paint()
            ..color = _gold.withValues(alpha: 0.5 * (1 - beat))
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5,
        );
      } else if (since < 1.1) {
        // Just picked up: a burst.
        final u = since / 1.1;
        canvas.drawCircle(
          p,
          10 + 34 * Curves.easeOutCubic.transform(u),
          Paint()
            ..color = _goldBright.withValues(alpha: 0.8 * (1 - u))
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.5,
        );
      }
      canvas.drawCircle(
        p,
        11,
        Paint()
          ..color = Colors.black.withValues(alpha: 0.35)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
      );
      canvas.drawCircle(
        p,
        10,
        Paint()..color = collected ? _gold : const Color(0xFF0E2F50),
      );
      canvas.drawCircle(
        p,
        10,
        Paint()
          ..color = _goldBright
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
      _icon(
        canvas,
        collected ? Icons.check_rounded : Icons.shopping_bag_rounded,
        p,
        12,
        collected ? const Color(0xFF0E2F50) : _goldBright,
      );
    }

    // Home: a gold point on Ankara, and a welcome when the bags land.
    final home = at(_Film.places[0]);
    if (scene == _Film.last && motion) {
      final since = s - _Film.flightSeconds(_Film.last);
      for (var ring = 0; ring < 3; ring++) {
        final u = (since - ring * 0.35) / 1.4;
        if (u <= 0 || u >= 1) continue;
        canvas.drawCircle(
          home,
          6 + 46 * Curves.easeOutCubic.transform(u),
          Paint()
            ..color = _goldBright.withValues(alpha: 0.85 * (1 - u))
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.5,
        );
      }
    }
    canvas.drawCircle(
      home,
      7,
      Paint()
        ..color = _goldBright.withValues(alpha: 0.5)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );
    canvas.drawCircle(home, 3.2, Paint()..color = Colors.white);
    canvas.drawCircle(
      home,
      5.5,
      Paint()
        ..color = _goldBright
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );
  }

  void _icon(
    Canvas canvas,
    IconData icon,
    Offset centre,
    double size,
    Color c,
  ) {
    final painter = TextPainter(
      text: TextSpan(
        text: String.fromCharCode(icon.codePoint),
        style: TextStyle(
          fontFamily: icon.fontFamily,
          package: icon.fontPackage,
          fontSize: size,
          color: c,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(
      canvas,
      centre - Offset(painter.width / 2, painter.height / 2),
    );
  }

  /// Thin cloud, drifting between the map and the eagle.
  void _clouds(
    Canvas canvas,
    Size size,
    _Cam cam,
    double k,
    Offset centre,
    double t,
  ) {
    const clouds = <(double, double, double)>[
      (18, 44, 1.0),
      (44, 36, 0.8),
      (-20, 46, 1.2),
      (-70, 34, 1.1),
      (-110, 46, 0.9),
      (75, 42, 1.3),
      (120, 28, 1.0),
      (30, 30, 0.7),
    ];
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.055)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18);
    for (final (lon, lat, scale) in clouds) {
      final drift = motion ? t * 0.35 : 0;
      // Clouds sit above the land: they slide a little faster (parallax).
      final p = centre + (_ll(lon + drift, lat) - cam.centre) * k * 1.12;
      if (p.dx < -200 || p.dx > size.width + 200) continue;
      final w = (90 + 9 * k).clamp(90.0, 260.0) * scale;
      canvas.drawOval(
        Rect.fromCenter(center: p, width: w, height: w * 0.32),
        paint,
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: p + Offset(w * 0.22, -w * 0.08),
          width: w * 0.6,
          height: w * 0.24,
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_FilmPainter old) =>
      old.motion != motion || old.labels != labels;
}

// ---------------------------------------------------------------------------
// The eagle, seen from above. Local units: half the wingspan is 1; the bird
// looks along +x, its right wing along +y.
// ---------------------------------------------------------------------------

const _featherDark = Color(0xFF24170D);
const _featherBrown = Color(0xFF5B3F23);
const _featherGold = Color(0xFFB98A45);

void _eagle(
  Canvas canvas,
  Offset at,
  double wingspan,
  _Bird bird,
  double t,
  int bags,
) {
  final unit = wingspan / 2;
  // Wingbeat: about two a second in powered flight, a slow sway when soaring.
  final beat = math.sin(t * 2 * math.pi * 2.1);
  final sway = math.sin(t * 2 * math.pi * 0.35);
  final lift = bird.flap * beat + (1 - bird.flap) * 0.25 * sway;
  // Wings look shorter from above as they rise or fall.
  final reach = 1 - 0.30 * bird.flap * (0.5 + 0.5 * beat) - 0.04 * lift.abs();
  final sweep = 0.10 * bird.flap * math.cos(t * 2 * math.pi * 2.1);

  // Shadow on the map: lower right, softer and smaller.
  canvas.save();
  canvas.translate(at.dx + unit * 0.22, at.dy + unit * 0.30);
  canvas.rotate(bird.heading);
  canvas.scale(unit * 0.92);
  final shadow = Paint()
    ..color = Colors.black.withValues(alpha: 0.30)
    ..maskFilter = MaskFilter.blur(BlurStyle.normal, 7 / unit);
  for (final side in const [1.0, -1.0]) {
    canvas.save();
    canvas.scale(1, side * reach * (1 + 0.12 * side * bird.turn));
    canvas.drawPath(_wingOutline(sweep), shadow);
    for (final f in _primaries(sweep)) {
      canvas.drawPath(f, shadow);
    }
    canvas.restore();
  }
  canvas.drawPath(_bodyPath, shadow);
  canvas.drawPath(_tailPath, shadow);
  canvas.restore();

  // What it has bought so far: bags on a cord from its talons, trailing
  // behind and swinging out on the turns.
  if (bags > 0) {
    final cos = math.cos(bird.heading), sin = math.sin(bird.heading);
    Offset local(double x, double y) =>
        at + Offset(x * cos - y * sin, x * sin + y * cos) * unit;
    final cord = Path()..moveTo(at.dx, at.dy);
    final spots = <Offset>[];
    for (var b = 0; b < bags; b++) {
      final back = 0.92 + 0.34 * b;
      final swing =
          0.07 * math.sin(t * 3.1 + b * 1.4) - bird.turn * 0.22 * back;
      final p = local(-back, swing);
      spots.add(p);
      cord.lineTo(p.dx, p.dy);
    }
    canvas.drawPath(
      cord,
      Paint()
        ..color = _goldBright.withValues(alpha: 0.8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
    for (final p in spots) {
      _bag(canvas, p, unit * 0.27);
    }
  }

  canvas.save();
  canvas.translate(at.dx, at.dy);
  canvas.rotate(bird.heading);
  canvas.scale(unit);
  final hair = 1 / unit; // one screen pixel, in local units

  // Tail: a fan, lighter across the middle and dark at the tips.
  canvas.drawPath(
    _tailPath,
    Paint()
      ..shader = ui.Gradient.linear(
        const Offset(-0.26, 0),
        const Offset(-0.66, 0),
        [_featherBrown, const Color(0xFF8E6C40), _featherDark],
        const [0, 0.55, 1],
      ),
  );
  final quill = Paint()
    ..color = Colors.black.withValues(alpha: 0.35)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.1 * hair;
  for (var i = 1; i < 7; i++) {
    final y = -0.19 + 0.38 * i / 7;
    canvas.drawLine(Offset(-0.30, y * 0.28), Offset(-0.60, y), quill);
  }
  canvas.drawPath(
    _tailPath,
    Paint()
      ..color = _featherGold.withValues(alpha: 0.5)
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = 1.2 * hair,
  );

  // Wings.
  for (final side in const [1.0, -1.0]) {
    canvas.save();
    // The inner wing of a turn shortens, the outer one stretches.
    canvas.scale(1, side * reach * (1 + 0.12 * side * bird.turn));
    final feathers = _primaries(sweep);
    final tipPaint = Paint()
      ..shader = ui.Gradient.linear(
        const Offset(0, 0.65),
        const Offset(0, 1.05),
        [const Color(0xFF3A2614), _featherDark],
      );
    for (final f in feathers) {
      canvas.drawPath(f, tipPaint);
      canvas.drawPath(
        f,
        Paint()
          ..color = _featherGold.withValues(alpha: 0.4)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.9 * hair,
      );
    }
    final wing = _wingOutline(sweep);
    canvas.drawPath(
      wing,
      Paint()
        ..shader = ui.Gradient.linear(
          const Offset(0.1, 0.05),
          const Offset(0.0, 0.85),
          [_featherBrown, const Color(0xFF3A2614)],
        ),
    );
    // Secondaries: the long flight feathers along the trailing edge.
    for (var i = 0; i < 9; i++) {
      final y = 0.14 + i * 0.066;
      canvas.drawLine(
        Offset(0.04 + 0.015 * i, y),
        Offset(-0.215 + 0.018 * i - (i > 6 ? 0.03 * (i - 6) : 0), y + 0.035),
        quill,
      );
    }
    // Coverts: the lighter, golden band behind the leading edge.
    canvas.drawPath(
      _coverts(sweep),
      Paint()
        ..shader = ui.Gradient.linear(
          const Offset(0.24, 0.1),
          const Offset(0.06, 0.7),
          [_featherGold, const Color(0xFF7A5630)],
        ),
    );
    final scallop = Paint()
      ..color = Colors.black.withValues(alpha: 0.28)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0 * hair;
    for (var i = 0; i < 8; i++) {
      final y = 0.12 + i * 0.075;
      canvas.drawArc(
        Rect.fromCircle(center: Offset(0.125 + 0.004 * i, y), radius: 0.045),
        2.2,
        1.6,
        false,
        scallop,
      );
      canvas.drawArc(
        Rect.fromCircle(
          center: Offset(0.19 + 0.004 * i, y + 0.03),
          radius: 0.04,
        ),
        2.2,
        1.6,
        false,
        scallop,
      );
    }
    // Sun on the leading edge.
    canvas.drawPath(
      _leadingEdge(sweep),
      Paint()
        ..color = _goldBright.withValues(alpha: 0.8)
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 1.6 * hair,
    );
    canvas.restore();
  }

  // Body: dark at the rump, golden towards the neck.
  canvas.drawPath(
    _bodyPath,
    Paint()
      ..shader = ui.Gradient.linear(
        const Offset(0.30, 0),
        const Offset(-0.32, 0),
        [_featherGold, _featherBrown, const Color(0xFF3A2614)],
        const [0, 0.45, 1],
      ),
  );
  canvas.drawPath(
    _bodyPath,
    Paint()
      ..shader = ui.Gradient.linear(
        const Offset(0, -0.12),
        const Offset(0, 0.12),
        [
          Colors.white.withValues(alpha: 0.18),
          Colors.white.withValues(alpha: 0),
          Colors.black.withValues(alpha: 0.24),
        ],
        const [0, 0.5, 1],
      ),
  );
  // Feathers down the back.
  final backFeather = Paint()
    ..color = Colors.black.withValues(alpha: 0.22)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.0 * hair;
  for (var row = 0; row < 5; row++) {
    final x = 0.16 - row * 0.085;
    for (final y in const [-0.045, 0.0, 0.045]) {
      canvas.drawArc(
        Rect.fromCircle(
          center: Offset(x + (y == 0 ? 0.04 : 0), y),
          radius: 0.04,
        ),
        2.25,
        1.8,
        false,
        backFeather,
      );
    }
  }

  // Beak: yellow at the base, hooked and dark at the tip.
  canvas.drawPath(
    Path()
      ..moveTo(0.395, -0.034)
      ..quadraticBezierTo(0.465, -0.034, 0.505, 0.006)
      ..quadraticBezierTo(0.46, 0.034, 0.395, 0.034)
      ..close(),
    Paint()
      ..shader = ui.Gradient.linear(
        const Offset(0.40, 0),
        const Offset(0.505, 0),
        [
          const Color(0xFFF6C445),
          const Color(0xFFE09A1E),
          const Color(0xFF2A1A0C),
        ],
        const [0, 0.62, 0.9],
      ),
  );
  // Head and nape: the golden hackles the bird is named for.
  canvas.drawPath(
    _headPath,
    Paint()
      ..shader = ui.Gradient.radial(
        const Offset(0.37, -0.02),
        0.16,
        [
          const Color(0xFFEFD08E),
          const Color(0xFFC79A52),
          const Color(0xFF8A6332),
        ],
        const [0, 0.5, 1],
      ),
  );
  final hackle = Paint()
    ..color = const Color(0xFF6B4A22).withValues(alpha: 0.55)
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeWidth = 1.0 * hair;
  for (final y in const [-0.045, -0.015, 0.015, 0.045]) {
    canvas.drawLine(Offset(0.245, y * 1.3), Offset(0.30, y), hackle);
  }
  // Eyes under a heavy brow: the eagle's stare.
  for (final side in const [1.0, -1.0]) {
    canvas.drawCircle(
      Offset(0.385, side * 0.050),
      0.014,
      Paint()..color = const Color(0xFFF0B429),
    );
    canvas.drawCircle(
      Offset(0.387, side * 0.050),
      0.008,
      Paint()..color = const Color(0xFF120A04),
    );
    canvas.drawLine(
      Offset(0.355, side * 0.070),
      Offset(0.412, side * 0.046),
      Paint()
        ..color = const Color(0xFF5A3C1C)
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 2.2 * hair,
    );
  }
  canvas.restore();
}

/// A gold shopping bag, upright, with [p] at the top of its handles.
void _bag(Canvas canvas, Offset p, double size) {
  final body = RRect.fromRectAndCorners(
    Rect.fromLTWH(p.dx - size / 2, p.dy + size * 0.22, size, size * 0.95),
    topLeft: Radius.circular(size * 0.06),
    topRight: Radius.circular(size * 0.06),
    bottomLeft: Radius.circular(size * 0.16),
    bottomRight: Radius.circular(size * 0.16),
  );
  canvas.drawRRect(
    body.shift(Offset(size * 0.12, size * 0.16)),
    Paint()
      ..color = Colors.black.withValues(alpha: 0.28)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, size * 0.12),
  );
  final handle = Paint()
    ..color = const Color(0xFFFFE7A8)
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeWidth = math.max(1.2, size * 0.07);
  canvas.drawArc(
    Rect.fromLTWH(p.dx - size * 0.24, p.dy, size * 0.48, size * 0.5),
    math.pi,
    math.pi,
    false,
    handle,
  );
  canvas.drawRRect(
    body,
    Paint()
      ..shader = ui.Gradient.linear(
        body.outerRect.topLeft,
        body.outerRect.bottomRight,
        [const Color(0xFFFFE08A), _gold, const Color(0xFFA9781F)],
        const [0, 0.55, 1],
      ),
  );
  canvas.drawRRect(
    body,
    Paint()
      ..color = const Color(0xFF6E4E12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1,
  );
  // The fold along the top of the bag.
  canvas.drawLine(
    Offset(body.left + size * 0.08, body.top + size * 0.2),
    Offset(body.right - size * 0.08, body.top + size * 0.2),
    Paint()
      ..color = const Color(0xFF6E4E12).withValues(alpha: 0.6)
      ..strokeWidth = 1,
  );
}

final Path _bodyPath = Path()
  ..moveTo(0.33, 0)
  ..cubicTo(0.30, 0.075, 0.21, 0.118, 0.08, 0.115)
  ..cubicTo(-0.08, 0.11, -0.22, 0.085, -0.31, 0.05)
  ..lineTo(-0.31, -0.05)
  ..cubicTo(-0.22, -0.085, -0.08, -0.11, 0.08, -0.115)
  ..cubicTo(0.21, -0.118, 0.30, -0.075, 0.33, 0)
  ..close();

final Path _headPath = Path()
  ..moveTo(0.25, -0.062)
  ..cubicTo(0.30, -0.092, 0.39, -0.084, 0.418, -0.036)
  ..lineTo(0.418, 0.036)
  ..cubicTo(0.39, 0.084, 0.30, 0.092, 0.25, 0.062)
  ..close();

/// The tail fan, with a scalloped end: one bump per feather.
final Path _tailPath = () {
  final path = Path()
    ..moveTo(-0.27, -0.055)
    ..lineTo(-0.565, -0.19);
  const feathers = 7;
  for (var i = 0; i < feathers; i++) {
    final y0 = -0.19 + 0.38 * i / feathers;
    final y1 = -0.19 + 0.38 * (i + 1) / feathers;
    final mid = (y0 + y1) / 2;
    // The middle feathers are the longest.
    double x(double y) => -0.565 - 0.075 * (1 - (y / 0.19) * (y / 0.19));
    path.quadraticBezierTo(x(mid) - 0.035, mid, x(y1), y1);
  }
  return path
    ..lineTo(-0.27, 0.055)
    ..close();
}();

/// The right wing without its finger feathers. [sweep] moves the hand
/// forwards or backwards with the wingbeat.
Path _wingOutline(double sweep) {
  double sx(double x, double y) => x + sweep * y * y;
  return Path()
    ..moveTo(0.17, 0.05)
    ..quadraticBezierTo(sx(0.275, 0.25), 0.25, sx(0.245, 0.50), 0.50)
    ..quadraticBezierTo(sx(0.245, 0.64), 0.64, sx(0.175, 0.76), 0.76)
    ..quadraticBezierTo(sx(0.06, 0.79), 0.79, sx(-0.07, 0.72), 0.72)
    ..quadraticBezierTo(sx(-0.135, 0.68), 0.68, sx(-0.15, 0.57), 0.57)
    ..quadraticBezierTo(sx(-0.20, 0.52), 0.52, sx(-0.19, 0.41), 0.41)
    ..quadraticBezierTo(sx(-0.235, 0.35), 0.35, sx(-0.215, 0.25), 0.25)
    ..quadraticBezierTo(sx(-0.245, 0.17), 0.17, -0.21, 0.06)
    ..close();
}

Path _leadingEdge(double sweep) {
  double sx(double x, double y) => x + sweep * y * y;
  return Path()
    ..moveTo(0.18, 0.07)
    ..quadraticBezierTo(sx(0.275, 0.25), 0.25, sx(0.245, 0.50), 0.50)
    ..quadraticBezierTo(sx(0.245, 0.64), 0.64, sx(0.18, 0.75), 0.75);
}

Path _coverts(double sweep) {
  double sx(double x, double y) => x + sweep * y * y;
  return Path()
    ..moveTo(0.17, 0.05)
    ..quadraticBezierTo(sx(0.275, 0.25), 0.25, sx(0.245, 0.50), 0.50)
    ..quadraticBezierTo(sx(0.245, 0.64), 0.64, sx(0.175, 0.76), 0.76)
    ..quadraticBezierTo(sx(0.11, 0.74), 0.74, sx(0.09, 0.62), 0.62)
    ..quadraticBezierTo(sx(0.12, 0.42), 0.42, sx(0.09, 0.24), 0.24)
    ..quadraticBezierTo(0.07, 0.12, 0.03, 0.06)
    ..close();
}

/// The six long "finger" feathers at the wingtip, fanned.
List<Path> _primaries(double sweep) {
  double sx(double x, double y) => x + sweep * y * y;
  const count = 6;
  const lengths = [0.28, 0.33, 0.345, 0.325, 0.29, 0.235];
  final feathers = <Path>[];
  for (var i = 0; i < count; i++) {
    final u = i / (count - 1);
    final by = ui.lerpDouble(0.74, 0.70, u)!;
    final base = Offset(sx(ui.lerpDouble(0.165, -0.06, u)!, by), by);
    // Fan from a little forward of straight out to well back.
    final angle = ui.lerpDouble(0.50, -0.78, u)! + sweep * 1.6;
    final dir = Offset(math.sin(angle), math.cos(angle));
    final across = Offset(dir.dy, -dir.dx);
    const w = 0.037;
    final tip = base + dir * lengths[i];
    final mid = base + dir * (lengths[i] * 0.62);
    feathers.add(
      Path()
        ..moveTo(base.dx + across.dx * w, base.dy + across.dy * w)
        ..quadraticBezierTo(
          mid.dx + across.dx * w * 1.25,
          mid.dy + across.dy * w * 1.25,
          tip.dx,
          tip.dy,
        )
        ..quadraticBezierTo(
          mid.dx - across.dx * w * 1.25,
          mid.dy - across.dy * w * 1.25,
          base.dx - across.dx * w,
          base.dy - across.dy * w,
        )
        ..close(),
    );
  }
  return feathers;
}
