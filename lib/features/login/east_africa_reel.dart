import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../app/market.dart';
import '../../app/theme.dart';
import '../../app/tokens.dart';
import '../../l10n/l10n.dart';
import '../../ui/components/country_picker.dart';

/// The East Africa shop's sign-in panel: an animated map of the Horn of
/// Africa that visits each country we deliver to, in a random order, with
/// its flag and a fact, and shows the Red Sea shipping lane with ships
/// moving through Bab-el-Mandeb. Drawn in code (no video file), so it is
/// sharp at any size and costs nothing to download.
///
/// The outlines are simplified on purpose: they are a picture, not a map
/// to navigate by.
class EastAfricaReel extends StatefulWidget {
  const EastAfricaReel({super.key});

  /// How long each country (and the sea) stays on screen.
  static const sceneSeconds = 5.0;

  @override
  State<EastAfricaReel> createState() => _EastAfricaReelState();
}

/// What the reel is showing: one country, or the sea lane.
enum _Scene { kenya, djibouti, somalia, somaliland, ethiopia, sea }

extension on _Scene {
  ShopCountry? get country => switch (this) {
    _Scene.kenya => ShopCountry.kenya,
    _Scene.djibouti => ShopCountry.djibouti,
    _Scene.somalia => ShopCountry.somalia,
    _Scene.somaliland => ShopCountry.somaliland,
    _Scene.ethiopia => ShopCountry.ethiopia,
    _Scene.sea => null,
  };

  String fact(AppLocalizations l) => switch (this) {
    _Scene.kenya => l.reelKenya,
    _Scene.djibouti => l.reelDjibouti,
    _Scene.somalia => l.reelSomalia,
    _Scene.somaliland => l.reelSomaliland,
    _Scene.ethiopia => l.reelEthiopia,
    _Scene.sea => l.reelSeaBody,
  };

  String title(AppLocalizations l) => country?.label(l) ?? l.reelSeaTitle;

  /// Where the camera looks: (longitude, latitude) and zoom.
  (double, double, double) get camera => switch (this) {
    _Scene.kenya => (38.0, 0.8, 1.25),
    _Scene.djibouti => (42.8, 11.6, 1.9),
    _Scene.somalia => (46.0, 5.0, 1.2),
    _Scene.somaliland => (45.6, 9.8, 1.7),
    _Scene.ethiopia => (39.8, 8.6, 1.2),
    _Scene.sea => (45.0, 9.0, 1.0),
  };
}

class _EastAfricaReelState extends State<EastAfricaReel>
    with SingleTickerProviderStateMixin {
  final _random = math.Random();
  final _time = ValueNotifier<double>(0);
  late final Ticker _ticker = createTicker(_tick);
  late List<_Scene> _order = _shuffled(null);
  int _index = 0;
  _Scene _previous = _Scene.sea;
  double _sceneStart = 0;

  _Scene get _scene => _order[_index];

  /// Every scene once, in a new random order, not starting with [last].
  List<_Scene> _shuffled(_Scene? last) {
    final list = [..._Scene.values]..shuffle(_random);
    if (list.first == last) list.add(list.removeAt(0));
    return list;
  }

  void _tick(Duration elapsed) {
    final t = elapsed.inMicroseconds / 1e6;
    if (t - _sceneStart >= EastAfricaReel.sceneSeconds) {
      setState(() {
        _previous = _scene;
        _sceneStart = t;
        if (++_index >= _order.length) {
          _order = _shuffled(_previous);
          _index = 0;
        }
      });
    }
    _time.value = t;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Still moves to the next country when motion is reduced, but slowly
    // and without waves or ships (see _MapPainter.motion).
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
    final scene = _scene;
    return ClipRRect(
      borderRadius: OPRadius.panelAll,
      child: Stack(
        fit: StackFit.expand,
        children: [
          RepaintBoundary(
            child: CustomPaint(
              painter: _MapPainter(
                time: _time,
                sceneStart: _sceneStart,
                scene: scene,
                previous: _previous,
                motion: motion,
                direction: Directionality.of(context),
                labels: _Labels(
                  redSea: l.reelRedSea,
                  gulfOfAden: l.reelGulfOfAden,
                  indianOcean: l.reelIndianOcean,
                  babElMandeb: l.reelBabElMandeb,
                  countries: {
                    for (final s in _Scene.values)
                      if (s.country case final c?) s: c.label(l),
                  },
                ),
              ),
            ),
          ),
          // Which scene of the loop this is: "02 / 06".
          PositionedDirectional(
            top: OPSpace.md,
            end: OPSpace.md,
            child: Text(
              '${(_index + 1).toString().padLeft(2, '0')} / '
              '${_order.length.toString().padLeft(2, '0')}',
              style: context.text.labelSmall!.copyWith(
                color: Colors.white.withValues(alpha: 0.7),
                letterSpacing: 2,
                fontFeatures: const [ui.FontFeature.tabularFigures()],
              ),
            ),
          ),
          // Flag, name and fact on frosted glass.
          PositionedDirectional(
            start: OPSpace.md,
            end: OPSpace.md,
            bottom: OPSpace.md,
            child: AnimatedSwitcher(
              // One caption leaves before the next arrives: each uses only
              // its half of the time (the old one runs this backwards).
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
              child: _Caption(key: ValueKey(scene), scene: scene),
            ),
          ),
        ],
      ),
    );
  }
}

const _gold = Color(0xFFD4A548);
const _sea = Color(0xFF0B2B4C);

class _Caption extends StatelessWidget {
  const _Caption({super.key, required this.scene});
  final _Scene scene;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final text = context.text;
    final country = scene.country;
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
                  width: 66,
                  height: 44,
                  child: country == null
                      ? DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF1C5C8F), _sea],
                            ),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: _gold.withValues(alpha: 0.6),
                            ),
                          ),
                          child: const Icon(
                            Icons.directions_boat_filled_rounded,
                            color: _gold,
                          ),
                        )
                      : DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(5),
                            boxShadow: const [
                              BoxShadow(
                                color: Colors.black45,
                                blurRadius: 12,
                                offset: Offset(0, 4),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(5),
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                CustomPaint(painter: FlagPainter(country)),
                                // A soft sheen, like printed silk.
                                DecoratedBox(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [
                                        Colors.white.withValues(alpha: 0.25),
                                        Colors.white.withValues(alpha: 0),
                                        Colors.black.withValues(alpha: 0.12),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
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
                        scene.title(l),
                        style: text.headlineSmall!.copyWith(
                          color: Colors.white,
                          height: 1.1,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        scene.fact(l),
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

class _Labels {
  const _Labels({
    required this.redSea,
    required this.gulfOfAden,
    required this.indianOcean,
    required this.babElMandeb,
    required this.countries,
  });
  final String redSea, gulfOfAden, indianOcean, babElMandeb;
  final Map<_Scene, String> countries;
}

// ---------------------------------------------------------------------------
// Map outlines: (longitude, latitude), simplified. Neighbouring countries
// share the same border points, so the shapes meet without gaps.
// ---------------------------------------------------------------------------

typedef _LL = (double, double);

const List<_LL> _etEr = [
  (36.45, 14.3),
  (37.4, 14.4),
  (38.4, 14.45),
  (39.1, 14.7),
  (40.1, 14.45),
  (41.2, 13.3),
  (41.75, 12.75),
  (42.4, 12.45),
];
const List<_LL> _djEt = [
  (42.4, 12.45),
  (41.9, 12.1),
  (41.77, 11.6),
  (42.0, 11.15),
  (42.95, 11.0),
];
const List<_LL> _djCoast = [
  (42.4, 12.45),
  (43.12, 12.7),
  (43.4, 12.0),
  (42.75, 11.7),
  (43.25, 11.47),
];
const List<_LL> _slCoast = [
  (43.25, 11.47),
  (44.0, 10.6),
  (44.5, 10.4),
  (45.0, 10.45),
  (46.2, 10.8),
  (47.0, 11.1),
  (48.0, 11.2),
  (48.95, 11.25),
];
const List<_LL> _slSo = [(48.95, 11.25), (48.95, 9.5), (47.9, 8.0)];
const List<_LL> _slEt = [(42.95, 11.0), (44.0, 9.0), (46.0, 8.0), (47.9, 8.0)];
const List<_LL> _soCoast = [
  (48.95, 11.25),
  (51.2, 11.8),
  (51.4, 10.4),
  (50.8, 9.0),
  (49.8, 7.0),
  (48.0, 4.5),
  (46.0, 2.0),
  (44.0, 0.9),
  (43.0, 0.0),
  (41.55, -1.65),
];
const List<_LL> _soEt = [
  (47.9, 8.0),
  (46.4, 6.4),
  (45.0, 5.0),
  (44.0, 4.95),
  (42.9, 4.3),
  (41.9, 3.95),
];
const List<_LL> _keSo = [
  (41.9, 3.95),
  (41.0, 2.85),
  (40.99, -0.85),
  (41.55, -1.65),
];
const List<_LL> _keCoast = [
  (41.55, -1.65),
  (40.9, -2.3),
  (40.1, -3.2),
  (39.7, -4.05),
  (39.2, -4.7),
];
const List<_LL> _keSouthWest = [
  (39.2, -4.7),
  (37.7, -3.05),
  (34.0, -1.0),
  (33.95, 0.1),
  (34.5, 1.2),
  (35.0, 1.9),
  (34.9, 3.5),
  (35.9, 4.6),
];
const List<_LL> _keEt = [
  (41.9, 3.95),
  (41.0, 4.0),
  (39.8, 3.45),
  (38.1, 3.6),
  (36.9, 4.4),
  (35.9, 4.6),
];
const List<_LL> _etWest = [
  (35.9, 4.6),
  (35.3, 5.5),
  (34.0, 7.2),
  (33.0, 7.9),
  (34.1, 8.6),
  (34.3, 10.6),
  (35.3, 12.0),
  (36.1, 12.7),
  (36.45, 14.3),
];

List<_LL> _ring(List<List<_LL>> parts) => [for (final p in parts) ...p];

List<_LL> _rev(List<_LL> p) => p.reversed.toList();

final Map<_Scene, List<_LL>> _countries = {
  _Scene.kenya: _ring([_keSo, _keCoast, _keSouthWest, _rev(_keEt)]),
  _Scene.somalia: _ring([_rev(_slSo), _soCoast, _rev(_keSo), _rev(_soEt)]),
  _Scene.somaliland: _ring([_slCoast, _slSo, _rev(_slEt)]),
  _Scene.djibouti: _ring([
    _djCoast,
    [(42.95, 11.0)],
    _rev(_djEt),
  ]),
  _Scene.ethiopia: _ring([_etEr, _djEt, _slEt, _soEt, _keEt, _etWest]),
};

/// Africa's coast through the window, past its edges.
final List<_LL> _africa = _ring([
  [
    (10.0, 30.0),
    (35.0, 30.0),
    (38.3, 18.5),
    (38.6, 17.5),
    (39.2, 15.8),
    (39.45, 15.6),
    (40.1, 15.0),
    (41.2, 13.9),
    (42.5, 13.0),
  ],
  _djCoast.sublist(1),
  _slCoast.sublist(1),
  _soCoast.sublist(1),
  _keCoast.sublist(1),
  [(38.9, -6.5), (39.6, -20.0), (10.0, -20.0)],
]);

const List<_LL> _arabia = [
  (36.0, 30.0),
  (41.5, 18.0),
  (42.5, 17.0),
  (42.7, 15.7),
  (42.95, 14.8),
  (43.25, 13.3),
  (43.5, 12.65),
  (44.9, 12.8),
  (46.5, 13.4),
  (48.5, 14.0),
  (49.1, 14.5),
  (52.2, 15.6),
  (55.0, 17.0),
  (75.0, 30.0),
];

/// Lakes: centre, and radius in degrees (longitude, latitude).
const List<(_LL, double, double)> _lakes = [
  ((33.2, -1.0), 1.3, 1.4), // Victoria
  ((36.05, 3.6), 0.25, 1.0), // Turkana
  ((37.3, 12.0), 0.3, 0.3), // Tana
];

/// The Red Sea lane through Bab-el-Mandeb, and the way down to Mombasa.
const List<_LL> _laneNorth = [
  (36.6, 20.5),
  (38.6, 17.8),
  (40.6, 15.3),
  (42.2, 13.6),
  (43.4, 12.55),
  (45.2, 12.1),
  (47.8, 12.4),
  (50.8, 12.5),
  (53.0, 12.1),
  (56.0, 11.6),
];
const List<_LL> _laneSouth = [
  (50.8, 12.5),
  (52.0, 10.6),
  (51.6, 7.0),
  (49.5, 3.5),
  (46.5, 0.0),
  (43.0, -2.6),
  (40.0, -4.2),
];

const Map<_Scene, _LL> _ports = {
  _Scene.kenya: (39.67, -4.05), // Mombasa
  _Scene.djibouti: (43.15, 11.6), // Djibouti
  _Scene.somaliland: (45.03, 10.44), // Berbera
  _Scene.somalia: (45.34, 2.04), // Mogadishu
};

const Map<_Scene, _LL> _labelAt = {
  _Scene.kenya: (37.9, 0.6),
  _Scene.djibouti: (42.4, 11.55),
  _Scene.somalia: (44.6, 3.0),
  _Scene.somaliland: (45.9, 9.6),
  _Scene.ethiopia: (39.4, 8.6),
};

const _babElMandeb = (43.4, 12.6);

class _MapPainter extends CustomPainter {
  _MapPainter({
    required this.time,
    required this.sceneStart,
    required this.scene,
    required this.previous,
    required this.motion,
    required this.direction,
    required this.labels,
  }) : super(repaint: time);

  final ValueNotifier<double> time;
  final double sceneStart;
  final _Scene scene, previous;

  /// False when the shopper asked for less motion: no waves, still ships,
  /// no camera glide.
  final bool motion;
  final TextDirection direction;
  final _Labels labels;

  @override
  void paint(Canvas canvas, Size size) {
    final t = time.value;
    final sceneT = t - sceneStart;
    // A slow, cinematic glide between scenes.
    final glide = motion
        ? Curves.easeInOutCubic.transform((sceneT / 2.2).clamp(0.0, 1.0))
        : 1.0;
    final fadeIn = Curves.easeOutCubic.transform(
      ((sceneT - 0.4) / 1.2).clamp(0.0, 1.0),
    );

    // Camera: glide from the last scene's view to this one's, then drift in.
    final (pLon, pLat, pZoom) = previous.camera;
    final (cLon, cLat, cZoom) = scene.camera;
    final lon = ui.lerpDouble(pLon, cLon, glide)!;
    final lat = ui.lerpDouble(pLat, cLat, glide)!;
    final drift = motion
        ? 1 + 0.06 * (sceneT / EastAfricaReel.sceneSeconds)
        : 1;
    // Pull back a little mid-glide, like a camera crane.
    final crane = motion ? 1 - 0.12 * math.sin(glide * math.pi) : 1;
    final zoom = ui.lerpDouble(pZoom, cZoom, glide)! * drift * crane;
    // At zoom 1 the window lon 33–54, lat -6–18 about fits the panel.
    final base = math.min(size.width / 21, size.height / 24) * 1.15;
    final k = base * zoom;
    final centre = Offset(size.width / 2, size.height * 0.42);
    Offset at(_LL p) =>
        Offset(centre.dx + (p.$1 - lon) * k, centre.dy - (p.$2 - lat) * k);
    Path path(List<_LL> points) =>
        Path()..addPolygon([for (final p in points) at(p)], true);

    final rect = Offset.zero & size;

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
          center: Alignment(0, -0.16),
          radius: 0.8,
          colors: [
            const Color(0xFF1C5C8F).withValues(alpha: 0.55),
            const Color(0xFF1C5C8F).withValues(alpha: 0),
          ],
        ).createShader(rect),
    );
    _graticule(canvas, size, at);
    _waves(canvas, size, motion ? t : 0);

    // Land: shallow-water glow along the coast, a soft shadow, then the
    // land itself, lit from above.
    final land = [path(_africa), path(_arabia)];
    final socotra = Path()
      ..addOval(
        Rect.fromCenter(
          center: at((53.9, 12.5)),
          width: 1.5 * k,
          height: 0.5 * k,
        ),
      );
    land.add(socotra);
    final shallows = Paint()
      ..color = const Color(0xFF4FB3D9).withValues(alpha: 0.22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 16
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
    final shadow = Paint()
      ..color = Colors.black.withValues(alpha: 0.45)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9);
    final landFill = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF353D46), Color(0xFF242A31)],
      ).createShader(rect);
    final coast = Paint()
      ..color = const Color(0xFF8FA3B5).withValues(alpha: 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (final p in land) {
      canvas.drawPath(p, shallows);
    }
    for (final p in land) {
      canvas.drawPath(p.shift(const Offset(0, 5)), shadow);
    }
    for (final p in land) {
      canvas.drawPath(p, landFill);
      canvas.drawPath(p, coast);
    }

    // Our countries: a lighter tone; this scene's rises in gold.
    final regionFill = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF46515D), Color(0xFF353F49)],
      ).createShader(rect);
    for (final shape in _countries.values) {
      canvas.drawPath(path(shape), regionFill);
    }
    final shimmer = motion ? 0.5 + 0.5 * math.sin(t * 1.6) : 0.5;
    for (final MapEntry(key: s, value: shape) in _countries.entries) {
      var glow = 0.0;
      if (s == scene) glow = fadeIn;
      if (s == previous && s != scene) glow = 1 - fadeIn;
      if (glow <= 0) continue;
      final p = path(shape);
      final b = p.getBounds();
      // Lifted: a deeper shadow, an outer glow, a gold gradient.
      canvas.drawPath(
        p.shift(Offset(0, 6 * glow)),
        Paint()
          ..color = Colors.black.withValues(alpha: 0.5 * glow)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
      );
      canvas.drawPath(
        p,
        Paint()
          ..color = _gold.withValues(alpha: 0.55 * glow)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 10
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
      );
      canvas.drawPath(
        p,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color.lerp(
                const Color(0xFFF3D58C),
                Colors.white,
                0.15 * shimmer,
              )!.withValues(alpha: glow),
              _gold.withValues(alpha: glow),
              const Color(0xFFA9792A).withValues(alpha: glow),
            ],
          ).createShader(b),
      );
      canvas.drawPath(
        p,
        Paint()
          ..color = const Color(0xFFFFF1C9).withValues(alpha: 0.9 * glow)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6,
      );
    }
    final border = Paint()
      ..color = Colors.white.withValues(alpha: 0.22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;
    for (final shape in _countries.values) {
      canvas.drawPath(path(shape), border);
    }
    for (final (c, rx, ry) in _lakes) {
      canvas.drawOval(
        Rect.fromCenter(center: at(c), width: rx * 2 * k, height: ry * 2 * k),
        Paint()..color = const Color(0xFF15466F),
      );
    }

    // The shipping lanes: a faint line with pulses of light running along
    // it, and the ships.
    final seaScene = scene == _Scene.sea;
    final strong = seaScene
        ? fadeIn
        : (previous == _Scene.sea ? 1 - fadeIn : 0.0);
    for (final lane in [_laneNorth, _laneSouth]) {
      final points = [for (final p in lane) at(p)];
      final line = Path()..addPolygon(points, false);
      canvas.drawPath(
        line,
        Paint()
          ..color = _gold.withValues(alpha: 0.22 + 0.35 * strong)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.1 + strong
          ..strokeCap = StrokeCap.round,
      );
      if (strong > 0) {
        canvas.drawPath(
          line,
          Paint()
            ..color = _gold.withValues(alpha: 0.35 * strong)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 8
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
        );
      }
      _pulses(canvas, line, motion ? t : 0, 0.4 + 0.6 * strong);
    }
    _ships(canvas, [for (final p in _laneNorth) at(p)], 7, t, 0.016);
    _ships(canvas, [for (final p in _laneSouth) at(p)], 3, t, 0.022);

    // Ports: soft rings, brightest in this scene's country.
    for (final MapEntry(key: s, value: p) in _ports.entries) {
      final o = at(p);
      final on = s == scene ? fadeIn : 0.0;
      for (var r = 0; r < 2; r++) {
        final ring = motion ? (t * 0.45 + p.$1 * 0.1 + r * 0.5) % 1.0 : 0.5;
        canvas.drawCircle(
          o,
          3 + ring * (8 + 14 * on),
          Paint()
            ..color = _gold.withValues(alpha: (1 - ring) * (0.3 + 0.5 * on))
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.2,
        );
      }
      canvas.drawCircle(
        o,
        6,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.25 + 0.35 * on)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
      );
      canvas.drawCircle(o, 2.4 + 1.2 * on, Paint()..color = Colors.white);
    }

    // Bab-el-Mandeb: marked in the sea and Djibouti scenes.
    final strait = switch (scene) {
      _Scene.sea || _Scene.djibouti => fadeIn,
      _ =>
        previous == _Scene.sea || previous == _Scene.djibouti
            ? 1 - fadeIn
            : 0.0,
    };
    if (strait > 0) {
      final o = at(_babElMandeb);
      final ring = motion ? (t * 0.6) % 1.0 : 0.4;
      canvas.drawCircle(
        o,
        8 + 14 * ring,
        Paint()
          ..color = Colors.white.withValues(alpha: (1 - ring) * 0.8 * strait)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4,
      );
      canvas.drawCircle(
        o,
        3,
        Paint()..color = Colors.white.withValues(alpha: strait),
      );
      // Leader line up to the name.
      final tag = o + const Offset(0, -34);
      canvas.drawLine(
        o + const Offset(0, -6),
        tag + const Offset(0, 8),
        Paint()
          ..color = Colors.white.withValues(alpha: 0.6 * strait)
          ..strokeWidth = 1,
      );
      _label(
        canvas,
        labels.babElMandeb.toUpperCase(),
        tag,
        10.5,
        Colors.white.withValues(alpha: strait),
        bold: true,
        spacing: 1.6,
        halo: true,
      );
    }

    // Sea names, wide-spaced like a chart.
    final seaText = Colors.white.withValues(alpha: 0.42 + 0.4 * strong);
    for (final (name, where, s) in [
      (labels.redSea, (39.4, 17.4), 11.0),
      (labels.gulfOfAden, (48.6, 12.65), 11.0),
      (labels.indianOcean, (50.0, 1.5), 13.0),
    ]) {
      _label(
        canvas,
        name.toUpperCase(),
        at(where),
        s,
        seaText,
        italic: true,
        spacing: 2.4,
      );
    }

    // This scene's country name on the map, rising into place.
    if (labels.countries[scene] case final name?) {
      _label(
        canvas,
        name.toUpperCase(),
        at(_labelAt[scene]!) + Offset(0, 8 * (1 - fadeIn)),
        13,
        const Color(0xFF241A08).withValues(alpha: 0.9 * fadeIn),
        bold: true,
        spacing: 2.2,
      );
    }

    // A slow sweep of light across the whole scene.
    if (motion) {
      final sweep = (t / 9) % 1.0;
      final x = -size.width * 0.5 + sweep * size.width * 2;
      canvas.drawRect(
        rect,
        Paint()
          ..blendMode = BlendMode.plus
          ..shader = LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [
              Colors.white.withValues(alpha: 0),
              Colors.white.withValues(alpha: 0.05),
              Colors.white.withValues(alpha: 0),
            ],
          ).createShader(Rect.fromLTWH(x - 160, 0, 320, size.height)),
      );
    }

    // Vignette, so the eye stays in the middle.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          radius: 0.95,
          colors: [
            Colors.black.withValues(alpha: 0),
            Colors.black.withValues(alpha: 0.5),
          ],
          stops: const [0.55, 1],
        ).createShader(rect),
    );

    // How far through this scene: a fine gold line along the top.
    final progress = (sceneT / EastAfricaReel.sceneSeconds).clamp(0.0, 1.0);
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, 2),
      Paint()..color = Colors.white.withValues(alpha: 0.12),
    );
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width * progress, 2),
      Paint()..color = _gold,
    );
  }

  /// Faint dotted lines of longitude and latitude every 5°.
  void _graticule(Canvas canvas, Size size, Offset Function(_LL) at) {
    final dot = Paint()..color = Colors.white.withValues(alpha: 0.07);
    for (var lon = 20.0; lon <= 70; lon += 5) {
      final x = at((lon, 0)).dx;
      if (x < 0 || x > size.width) continue;
      for (var y = 0.0; y < size.height; y += 6) {
        canvas.drawCircle(Offset(x, y), 0.7, dot);
      }
    }
    for (var lat = -20.0; lat <= 30; lat += 5) {
      final y = at((0, lat)).dy;
      if (y < 0 || y > size.height) continue;
      for (var x = 0.0; x < size.width; x += 6) {
        canvas.drawCircle(Offset(x, y), 0.7, dot);
      }
    }
  }

  /// Faint moving swells over the sea.
  void _waves(Canvas canvas, Size size, double t) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.045)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (var y = 10.0, row = 0; y < size.height; y += 26, row++) {
      final p = Path()..moveTo(0, y);
      for (var x = 0.0; x <= size.width; x += 10) {
        p.lineTo(
          x,
          y +
              2.4 * math.sin(x / 46 + t * 0.9 + row * 0.8) +
              1.2 * math.sin(x / 17 - t * 1.4 + row),
        );
      }
      canvas.drawPath(p, paint);
    }
  }

  /// Short pulses of light travelling along [line].
  void _pulses(Canvas canvas, Path line, double t, double strength) {
    final metric = line.computeMetrics().first;
    const count = 3, length = 46.0;
    for (var i = 0; i < count; i++) {
      final f = (t * 0.07 + i / count) % 1.0;
      final end = f * (metric.length + length);
      final start = math.max(0.0, end - length);
      if (start >= metric.length) continue;
      final seg = metric.extractPath(start, math.min(end, metric.length));
      canvas.drawPath(
        seg,
        Paint()
          ..color = const Color(0xFFFFE3A0).withValues(alpha: 0.75 * strength)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4
          ..strokeCap = StrokeCap.round
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.5),
      );
    }
  }

  /// [count] ships spread along [points], moving at [speed] laps a second:
  /// a small hull pointing the way it sails, with a fading wake.
  void _ships(
    Canvas canvas,
    List<Offset> points,
    int count,
    double t,
    double speed,
  ) {
    final metric = (Path()..addPolygon(points, false)).computeMetrics().first;
    for (var i = 0; i < count; i++) {
      final f = ((motion ? t * speed : 0) + i / count) % 1.0;
      final d = f * metric.length;
      final tangent = metric.getTangentForOffset(d);
      if (tangent == null) continue;
      final o = tangent.position;
      // Wake: a few segments behind, fading out.
      for (var s = 0; s < 5; s++) {
        final a = d - 6 - s * 6;
        if (a <= 0) break;
        canvas.drawPath(
          metric.extractPath(math.max(0, a - 6), a),
          Paint()
            ..color = Colors.white.withValues(alpha: 0.4 * (1 - s / 5))
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.2 - s * 0.3
            ..strokeCap = StrokeCap.round,
        );
      }
      canvas.drawCircle(
        o,
        7,
        Paint()
          ..color = _gold.withValues(alpha: 0.35)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
      );
      canvas.save();
      canvas.translate(o.dx, o.dy);
      canvas.rotate(math.atan2(tangent.vector.dy, tangent.vector.dx));
      canvas.drawPath(
        Path()
          ..moveTo(6, 0)
          ..quadraticBezierTo(2, -3, -5, -2.6)
          ..lineTo(-5, 2.6)
          ..quadraticBezierTo(2, 3, 6, 0)
          ..close(),
        Paint()..color = Colors.white,
      );
      canvas.restore();
    }
  }

  void _label(
    Canvas canvas,
    String text,
    Offset centre,
    double size,
    Color color, {
    bool italic = false,
    bool bold = false,
    double spacing = 0.4,
    bool halo = false,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          shadows: halo
              ? const [Shadow(color: Colors.black87, blurRadius: 6)]
              : null,
          color: color,
          fontSize: size,
          fontStyle: italic ? FontStyle.italic : FontStyle.normal,
          fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
          letterSpacing: spacing,
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: direction,
    )..layout(maxWidth: 220);
    painter.paint(
      canvas,
      centre - Offset(painter.width / 2, painter.height / 2),
    );
    painter.dispose();
  }

  @override
  bool shouldRepaint(_MapPainter old) =>
      old.scene != scene ||
      old.previous != previous ||
      old.sceneStart != sceneStart ||
      old.motion != motion ||
      old.labels != labels;
}

// ---------------------------------------------------------------------------
// Flags, drawn in code at 3:2.
// ---------------------------------------------------------------------------

/// The national flag of a [ShopCountry], simplified for small sizes.
class FlagPainter extends CustomPainter {
  const FlagPainter(this.country);
  final ShopCountry country;

  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width, h = s.height;
    void band(double top, double height, Color c) =>
        canvas.drawRect(Rect.fromLTWH(0, top, w, height), Paint()..color = c);

    switch (country) {
      case ShopCountry.kenya:
        // Black, red, green with white edges; Maasai shield and spears.
        final u = h / 20;
        band(0, 6 * u, Colors.black);
        band(6 * u, u, Colors.white);
        band(7 * u, 6 * u, const Color(0xFFBB0000));
        band(13 * u, u, Colors.white);
        band(14 * u, 6 * u, const Color(0xFF006600));
        final spear = Paint()
          ..color = Colors.white
          ..strokeWidth = math.max(1, h * 0.03);
        canvas.drawLine(
          Offset(w * 0.4, h * 0.08),
          Offset(w * 0.6, h * 0.92),
          spear,
        );
        canvas.drawLine(
          Offset(w * 0.6, h * 0.08),
          Offset(w * 0.4, h * 0.92),
          spear,
        );
        final shield = Rect.fromCenter(
          center: Offset(w / 2, h / 2),
          width: w * 0.2,
          height: h * 0.72,
        );
        canvas.drawOval(shield, Paint()..color = Colors.black);
        canvas.drawOval(
          Rect.fromCenter(
            center: shield.center,
            width: shield.width * 0.5,
            height: shield.height * 0.95,
          ),
          Paint()..color = const Color(0xFFBB0000),
        );
        canvas.drawOval(
          Rect.fromCenter(
            center: shield.center,
            width: shield.width * 0.16,
            height: shield.height * 0.3,
          ),
          Paint()..color = Colors.white,
        );
      case ShopCountry.djibouti:
        band(0, h / 2, const Color(0xFF6AB2E7));
        band(h / 2, h / 2, const Color(0xFF12AD2B));
        canvas.drawPath(
          Path()
            ..moveTo(0, 0)
            ..lineTo(h * 0.866, h / 2)
            ..lineTo(0, h)
            ..close(),
          Paint()..color = Colors.white,
        );
        canvas.drawPath(
          _star(Offset(h * 0.29, h / 2), h * 0.13),
          Paint()..color = const Color(0xFFD7141A),
        );
      case ShopCountry.somalia:
        band(0, h, const Color(0xFF4189DD));
        canvas.drawPath(
          _star(Offset(w / 2, h / 2), h * 0.3),
          Paint()..color = Colors.white,
        );
      case ShopCountry.somaliland:
        band(0, h / 3, const Color(0xFF006D21));
        band(h / 3, h / 3, Colors.white);
        band(2 * h / 3, h / 3, const Color(0xFFD21034));
        canvas.drawPath(
          _star(Offset(w / 2, h / 2), h * 0.13),
          Paint()..color = Colors.black,
        );
        final shahada = TextPainter(
          text: TextSpan(
            text: 'لا إله إلا الله محمد رسول الله',
            style: TextStyle(color: Colors.white, fontSize: h * 0.17),
          ),
          textDirection: TextDirection.rtl,
          maxLines: 1,
        )..layout(maxWidth: w * 0.9);
        shahada.paint(
          canvas,
          Offset((w - shahada.width) / 2, (h / 3 - shahada.height) / 2),
        );
        shahada.dispose();
      case ShopCountry.ethiopia:
        band(0, h / 3, const Color(0xFF078930));
        band(h / 3, h / 3, const Color(0xFFFCDD09));
        band(2 * h / 3, h / 3, const Color(0xFFDA121A));
        final c = Offset(w / 2, h / 2);
        final r = h * 0.3;
        canvas.drawCircle(c, r, Paint()..color = const Color(0xFF0F47AF));
        final yellow = Paint()
          ..color = const Color(0xFFFCDD09)
          ..style = PaintingStyle.stroke
          ..strokeWidth = math.max(0.8, h * 0.025);
        canvas.drawPath(_star(c, r * 0.72, pentagram: true), yellow);
        for (var i = 0; i < 5; i++) {
          final a = -math.pi / 2 + math.pi / 5 + i * 2 * math.pi / 5;
          final d = Offset(math.cos(a), math.sin(a));
          canvas.drawLine(c + d * r * 0.35, c + d * r * 0.85, yellow);
        }
    }
  }

  /// A five-pointed star; [pentagram] gives the outline drawn in one line.
  static Path _star(Offset c, double r, {bool pentagram = false}) {
    final path = Path();
    if (pentagram) {
      for (var i = 0; i <= 5; i++) {
        final a = -math.pi / 2 + i * 4 * math.pi / 5;
        final p = c + Offset(math.cos(a), math.sin(a)) * r;
        i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
      }
      return path;
    }
    for (var i = 0; i < 10; i++) {
      final a = -math.pi / 2 + i * math.pi / 5;
      final radius = i.isEven ? r : r * 0.4;
      final p = c + Offset(math.cos(a), math.sin(a)) * radius;
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    return path..close();
  }

  @override
  bool shouldRepaint(FlagPainter old) => old.country != country;
}
