import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/motion.dart';
import '../../data/models/garment.dart';
import '../../data/models/outfit.dart';
import '../../l10n/l10n.dart';
import '../../l10n/labels.dart';
import 'figure/figure.dart';
import 'model3d/model3d.dart';
import '../../data/model_art.dart';

/// The animated, drawn fashion model wearing a look.
///
/// A [Stack] of layers on one canvas ([FigureCanvas]): hair behind, the
/// body, eyelids, then bottoms → shoes → top or dress → outerwear →
/// accessory → hair (or hijab) → cap or sunglasses → jewellery. Every layer
/// is drawn in code (lib/ui/model/figure/), so any product with a
/// `garmentType` shows in its own colour and print.
///
/// It breathes, blinks every few seconds and its hair sways a little; a new
/// piece fades and slides on; [bounce] changing plays a quick turn (for
/// "Shuffle"). All of that is off when the user asks for reduced motion.
/// The idle motion moves finished layers as a whole, so nothing is redrawn
/// frame by frame.
///
/// When [ModelArt] has a body picture for this skin tone and hair, pictures
/// are stacked instead (2:3). Pieces without a picture yet are left off;
/// the builder lists them as "Preview coming soon".
class FashionModel extends ConsumerWidget {
  const FashionModel({
    super.key,
    required this.outfit,
    this.skinTone = SkinTone.medium,
    this.figure = ModelFigure.woman,
    this.styling = ModelStyling.standard,
    this.semanticLabel,
    this.idle = true,
    this.bounce,
    this.live3d = false,
  });

  /// Shows the realistic 3D model (web, WebGL) instead of the 2D one, with
  /// the 2D model as the fallback. Only for the big models (Outfit Builder,
  /// home hero), never thumbnails: each 3D model is a WebGL canvas.
  final bool live3d;

  /// Turns the idle motion (breathing, blinking, hair) on or off for every
  /// model, e.g. off in tests. Reduced motion turns it off too.
  static bool idleMotion = true;

  final Outfit outfit;
  final SkinTone skinTone;
  final ModelFigure figure;

  /// Hair colour and cut, sunglasses and jewellery.
  final ModelStyling styling;

  /// Overrides the generated description for screen readers.
  final String? semanticLabel;

  /// Breathes and blinks. Off for small thumbnails in lists.
  final bool idle;

  /// Changing this plays a quick turn, e.g. a shuffle count.
  final Object? bounce;

  /// "Woman model with medium skin tone and black long hair, wearing
  /// base layers, sunglasses" — for screen readers.
  String _describe(BuildContext context) {
    final l = context.l10n;
    final tr = l.localeName.startsWith('tr');
    // Mid-sentence words are lower case; Turkish dotted/dotless i kept right.
    String lower(String s) =>
        (tr ? s.replaceAll('I', 'ı').replaceAll('İ', 'i') : s).toLowerCase();

    final figureName = figure.labelOf(context);
    final tone = lower(skinTone.labelOf(context));
    final wearing = outfit.describe(l);
    var text = styling.hijabOn(figure)
        ? l.modelDescribeHijab(
            figureName,
            tone,
            lower(styling.hijabColour.labelOf(context)),
            wearing,
          )
        : l.modelDescribeHair(
            figureName,
            tone,
            lower(styling.hairColour.labelOf(context)),
            lower(styling.hairStyle.labelOf(context, figure)),
            wearing,
          );
    if (styling.sunglasses) text = l.modelWithSunglasses(text);
    if (styling.jewellery) text = l.modelWithJewellery(text);
    return text;
  }

  /// Width over height of the drawn model.
  static double get drawnAspectRatio =>
      FigureCanvas.size.width / FigureCanvas.size.height;

  /// Width over height of the illustrated model.
  static double get pictureAspectRatio =>
      ModelArt.canvas.width / ModelArt.canvas.height;

  /// The pictures for this look, or null when it is drawn.
  ModelLayers? _layers(ModelArt art) => art.layers(
    outfit: outfit,
    figure: figure,
    tone: skinTone,
    styling: styling,
  );

  /// Width over height of the model as it will show with [art], so layouts
  /// can size around it.
  double aspectRatioWith(ModelArt art) =>
      _layers(art) == null ? drawnAspectRatio : pictureAspectRatio;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final label = semanticLabel ?? _describe(context);
    final layers = _layers(ref.watch(modelArtNowProvider));

    return Semantics(
      label: label,
      image: true,
      excludeSemantics: true,
      child: live3d && idle
          ? Model3DView(
              outfit: outfit,
              figure: figure,
              skinTone: skinTone,
              styling: styling,
              bounce: bounce,
              fallback: layers != null
                  ? _PictureModel(layers: layers)
                  : _drawn(),
            )
          : layers != null
          ? _PictureModel(layers: layers)
          : _drawn(),
    );
  }

  Widget _drawn() => _DrawnModel(
    outfit: outfit,
    skinTone: skinTone,
    figure: figure,
    styling: styling,
    idle: idle,
    bounce: bounce,
  );
}

/// The illustrated model: [ModelLayers] stacked on the 2:3 canvas. Each
/// layer fades in over [OPMotion.layerFade] once its picture has loaded, and
/// fades out when taken off. The current body picture is preloaded, so a
/// new skin tone or hair crossfades without a blank frame.
class _PictureModel extends StatefulWidget {
  const _PictureModel({required this.layers});

  final ModelLayers layers;

  @override
  State<_PictureModel> createState() => _PictureModelState();
}

class _PictureModelState extends State<_PictureModel> {
  String? _preloaded;

  void _preload() {
    final body = widget.layers.body;
    if (body == _preloaded) return;
    _preloaded = body;
    precacheImage(AssetImage(body), context, onError: (_, _) {});
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _preload();
  }

  @override
  void didUpdateWidget(covariant _PictureModel oldWidget) {
    super.didUpdateWidget(oldWidget);
    _preload();
  }

  @override
  Widget build(BuildContext context) {
    final layers = widget.layers;
    return AspectRatio(
      aspectRatio: FashionModel.pictureAspectRatio,
      child: Stack(
        fit: StackFit.expand,
        children: [
          _fade(layers.body),
          // Bottom, shoes, top, jacket (outerwear), accessory.
          for (final slot in GarmentSlot.values) _fade(layers.pieces[slot]),
          // Sunglasses, jewellery, hijab colour.
          for (final path in layers.extras) _fade(path),
        ],
      ),
    );
  }

  static Widget _fade(String? path) => AnimatedSwitcher(
    duration: OPMotion.layerFade,
    switchInCurve: OPMotion.enter,
    switchOutCurve: OPMotion.exit,
    layoutBuilder: (current, previous) =>
        Stack(fit: StackFit.expand, children: [...previous, ?current]),
    child: path == null
        ? const SizedBox.shrink(key: ValueKey('none'))
        : Image.asset(
            path,
            key: ValueKey(path),
            fit: BoxFit.contain,
            gaplessPlayback: true,
            filterQuality: FilterQuality.medium,
            // Fades in when decoded, not before, so it never pops.
            frameBuilder: (context, child, frame, sync) => sync
                ? child
                : AnimatedOpacity(
                    opacity: frame == null ? 0 : 1,
                    duration: OPMotion.layerFade,
                    curve: OPMotion.enter,
                    child: child,
                  ),
            // A broken file shows nothing rather than an error box.
            errorBuilder: (_, _, _) => const SizedBox.shrink(),
          ),
  );
}

/// The drawn model with its idle motion.
class _DrawnModel extends StatefulWidget {
  const _DrawnModel({
    required this.outfit,
    required this.skinTone,
    required this.figure,
    required this.styling,
    required this.idle,
    required this.bounce,
  });

  final Outfit outfit;
  final SkinTone skinTone;
  final ModelFigure figure;
  final ModelStyling styling;
  final bool idle;
  final Object? bounce;

  @override
  State<_DrawnModel> createState() => _DrawnModelState();
}

class _DrawnModelState extends State<_DrawnModel>
    with TickerProviderStateMixin {
  /// One slow breath; also drives the hair.
  late final AnimationController _breath = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 4200),
  );

  /// Counts down to the next blink, which happens in its last 170ms.
  late final AnimationController _blinkClock = AnimationController(vsync: this)
    ..addListener(_onBlinkTick)
    ..addStatusListener((status) {
      if (status == AnimationStatus.completed) _nextBlink();
    });

  /// How closed the eyes are. Only changes while blinking, so the lids
  /// repaint only then.
  final ValueNotifier<double> _closed = ValueNotifier(0);

  /// The quick turn when [_DrawnModel.bounce] changes.
  late final AnimationController _turn = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 460),
  );

  final _random = math.Random();
  static const _blinkLength = 170;
  bool _moving = false;

  void _nextBlink() {
    final wait = 3000 + _random.nextInt(3000);
    _blinkClock.duration = Duration(milliseconds: wait + _blinkLength);
    _blinkClock.forward(from: 0);
  }

  void _onBlinkTick() {
    final total = _blinkClock.duration!.inMilliseconds;
    final t =
        (_blinkClock.value * total - (total - _blinkLength)) / _blinkLength;
    _closed.value = t <= 0 ? 0 : math.sin(math.min(1.0, t) * math.pi);
  }

  bool get _allowed =>
      FashionModel.idleMotion && widget.idle && !OPMotion.reduced(context);

  void _sync() {
    final run = _allowed;
    if (run == _moving) return;
    _moving = run;
    if (run) {
      _breath.repeat();
      _nextBlink();
    } else {
      _breath.stop();
      _blinkClock.stop();
      _turn.stop();
      _closed.value = 0;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(covariant _DrawnModel old) {
    super.didUpdateWidget(old);
    _sync();
    if (old.bounce != widget.bounce &&
        FashionModel.idleMotion &&
        !OPMotion.reduced(context)) {
      _turn.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _breath.dispose();
    _blinkClock.dispose();
    _turn.dispose();
    _closed.dispose();
    super.dispose();
  }

  /// 0 → 1 → 0 over a breath.
  double get _inhale => 0.5 - 0.5 * math.cos(_breath.value * 2 * math.pi);

  @override
  Widget build(BuildContext context) {
    final w = widget;
    final reduced = OPMotion.reduced(context);
    final hijab = w.styling.hijabOn(w.figure);
    final accessory = w.outfit.accessory?.garment;
    final accessoryOverHair = accessory != null && overHair(accessory.type);
    final capUnderHijab = accessory?.type == GarmentType.cap && hijab;

    // Hair sways about the crown, a fraction of a degree.
    Widget sway(Widget child) => AnimatedBuilder(
      animation: _breath,
      child: child,
      builder: (context, child) => Transform.rotate(
        angle: 0.0045 * math.sin(_breath.value * 2 * math.pi + 0.9),
        alignment: const Alignment(0, -0.9),
        child: child,
      ),
    );

    Widget piece(GarmentSlot slot, {bool hidden = false}) {
      final spec = hidden ? null : w.outfit[slot]?.garment;
      final base =
          spec == null &&
          (slot == GarmentSlot.top ||
              (slot == GarmentSlot.bottom && !w.outfit.isFullLength));
      return _SettleLayer(
        slot: slot,
        reduced: reduced,
        layerKey:
            '${slot.name}:${spec == null ? (base ? 'base' : 'none') : w.outfit[slot]!.id}',
        child: spec == null && !base
            ? const SizedBox.expand()
            : CustomPaint(
                painter: _GarmentPainter(
                  spec: spec,
                  slot: slot,
                  figure: w.figure,
                  skin: w.skinTone.color,
                ),
              ),
      );
    }

    final layers = RepaintBoundary(
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (!hijab)
            sway(
              RepaintBoundary(
                child: CustomPaint(
                  painter: _HairPainter(w.figure, w.styling, front: false),
                ),
              ),
            ),
          RepaintBoundary(
            child: TweenAnimationBuilder<Color?>(
              tween: ColorTween(end: w.skinTone.color),
              duration: reduced ? Duration.zero : OPMotion.slow,
              curve: OPMotion.enter,
              builder: (context, skin, _) => CustomPaint(
                painter: _BodyPainter(
                  skin ?? w.skinTone.color,
                  w.figure,
                  w.styling.hairColour.color,
                ),
              ),
            ),
          ),
          RepaintBoundary(
            child: CustomPaint(
              painter: _LidPainter(_closed, w.figure, w.skinTone.color),
            ),
          ),
          piece(GarmentSlot.bottom),
          piece(GarmentSlot.shoes),
          piece(GarmentSlot.top),
          piece(GarmentSlot.outerwear),
          piece(GarmentSlot.accessory, hidden: accessoryOverHair),
          sway(
            RepaintBoundary(
              child: CustomPaint(
                painter: _HairPainter(w.figure, w.styling, front: true),
              ),
            ),
          ),
          _SettleLayer(
            slot: GarmentSlot.accessory,
            reduced: reduced,
            layerKey: accessoryOverHair && !capUnderHijab
                ? 'over:${w.outfit.accessory!.id}'
                : 'over:none',
            child: accessoryOverHair && !capUnderHijab
                ? CustomPaint(
                    painter: _GarmentPainter(
                      spec: accessory,
                      slot: GarmentSlot.accessory,
                      figure: w.figure,
                      skin: w.skinTone.color,
                    ),
                  )
                : const SizedBox.expand(),
          ),
          RepaintBoundary(
            child: CustomPaint(painter: _ExtrasPainter(w.figure, w.styling)),
          ),
        ],
      ),
    );

    // Breathing lifts the shoulders and chest a touch; the turn squeezes
    // the figure as if it spins on the spot, with a small hop.
    final animated = AnimatedBuilder(
      animation: Listenable.merge([_breath, _turn]),
      child: layers,
      builder: (context, child) {
        final b = _inhale;
        final turn = math.sin(_turn.value * math.pi);
        return LayoutBuilder(
          builder: (context, c) => Transform.translate(
            offset: Offset(0, -c.maxHeight * 0.022 * turn),
            child: Transform(
              alignment: Alignment.bottomCenter,
              transform: Matrix4.diagonal3Values(
                (1 + 0.0035 * b) * (1 - 0.16 * turn),
                1 + 0.006 * b,
                1,
              ),
              child: child,
            ),
          ),
        );
      },
    );

    return AspectRatio(
      aspectRatio: FashionModel.drawnAspectRatio,
      child: AnimatedSwitcher(
        duration: reduced ? Duration.zero : OPMotion.slow,
        switchInCurve: OPMotion.enter,
        switchOutCurve: OPMotion.exit,
        layoutBuilder: (current, previous) =>
            Stack(fit: StackFit.expand, children: [...previous, ?current]),
        child: KeyedSubtree(key: ValueKey(w.figure), child: animated),
      ),
    );
  }
}

/// One slot's layer. The new piece fades in and slides down into place
/// over 250ms whenever [layerKey] changes; with reduced motion it just
/// appears.
class _SettleLayer extends StatelessWidget {
  const _SettleLayer({
    required this.slot,
    required this.layerKey,
    required this.reduced,
    required this.child,
  });

  final GarmentSlot slot;
  final String layerKey;
  final bool reduced;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: reduced ? Duration.zero : OPMotion.medium,
      reverseDuration: reduced ? Duration.zero : OPMotion.fast,
      layoutBuilder: (current, previous) =>
          Stack(fit: StackFit.expand, children: [...previous, ?current]),
      transitionBuilder: (child, animation) {
        final fade = CurvedAnimation(
          parent: animation,
          curve: OPMotion.enter,
          reverseCurve: OPMotion.exit,
        );
        return FadeTransition(
          opacity: fade,
          child: SlideTransition(
            position: Tween(
              begin: const Offset(0, -0.014),
              end: Offset.zero,
            ).animate(fade),
            child: child,
          ),
        );
      },
      // Each piece is its own layer, so the entrance moves a finished
      // picture instead of redrawing the garment every frame.
      child: RepaintBoundary(key: ValueKey(layerKey), child: child),
    );
  }
}

/// Scales canvas space ([FigureCanvas.size]) to fit the widget.
void _toCanvasSpace(Canvas canvas, Size size) {
  final s = math.min(
    size.width / FigureCanvas.size.width,
    size.height / FigureCanvas.size.height,
  );
  canvas
    ..translate(
      (size.width - FigureCanvas.size.width * s) / 2,
      (size.height - FigureCanvas.size.height * s) / 2,
    )
    ..scale(s);
}

class _BodyPainter extends CustomPainter {
  _BodyPainter(this.skin, this.figure, this.hair);

  final Color skin;
  final ModelFigure figure;
  final Color hair;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    _toCanvasSpace(canvas, size);
    final a = Anatomy.of(figure);
    paintBody(canvas, a, skin);
    paintHead(canvas, a, skin, hair);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_BodyPainter old) =>
      old.skin != skin || old.figure != figure || old.hair != hair;
}

class _LidPainter extends CustomPainter {
  _LidPainter(this.closed, this.figure, this.skin) : super(repaint: closed);

  final ValueNotifier<double> closed;
  final ModelFigure figure;
  final Color skin;

  @override
  void paint(Canvas canvas, Size size) {
    if (closed.value <= 0) return;
    canvas.save();
    _toCanvasSpace(canvas, size);
    paintEyelids(canvas, Anatomy.of(figure), skin, closed.value);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_LidPainter old) =>
      old.figure != figure || old.skin != skin || old.closed != closed;
}

/// Hair behind the body ([front] false), or in front of the clothes with
/// the hijab in its place.
class _HairPainter extends CustomPainter {
  _HairPainter(this.figure, this.styling, {required this.front});

  final ModelFigure figure;
  final ModelStyling styling;
  final bool front;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    _toCanvasSpace(canvas, size);
    final a = Anatomy.of(figure);
    final hair = styling.hairColour.color;
    if (!front) {
      paintHairBack(canvas, a, styling.hairStyle, hair);
    } else if (styling.hijabOn(figure)) {
      paintHijab(canvas, a, styling.hijabColour.color);
    } else {
      paintHairFront(canvas, a, styling.hairStyle, hair);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_HairPainter old) =>
      old.figure != figure || old.styling != styling || old.front != front;
}

/// Sunglasses and jewellery from the styling controls.
class _ExtrasPainter extends CustomPainter {
  _ExtrasPainter(this.figure, this.styling);

  final ModelFigure figure;
  final ModelStyling styling;

  @override
  void paint(Canvas canvas, Size size) {
    if (!styling.sunglasses && !styling.jewellery) return;
    canvas.save();
    _toCanvasSpace(canvas, size);
    final a = Anatomy.of(figure);
    if (styling.sunglasses) paintSunglasses(canvas, a);
    if (styling.jewellery) {
      paintJewellery(
        canvas,
        a,
        hijab: styling.hijabOn(figure),
        earsShow:
            figure == ModelFigure.woman &&
            styling.hairStyle.drawn != HairStyle.signature,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ExtrasPainter old) =>
      old.figure != figure || old.styling != styling;
}

/// One garment, or the plain grey base layer for an empty top or bottom
/// ([spec] null).
class _GarmentPainter extends CustomPainter {
  _GarmentPainter({
    required this.spec,
    required this.slot,
    required this.figure,
    required this.skin,
  });

  final GarmentSpec? spec;
  final GarmentSlot slot;
  final ModelFigure figure;
  final Color skin;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    _toCanvasSpace(canvas, size);
    final spec = this.spec;
    if (spec != null) {
      paintGarment(
        canvas,
        spec.type,
        spec.colour.color,
        pattern: spec.pattern,
        figure: figure,
        skin: skin,
      );
    } else if (slot == GarmentSlot.top) {
      paintBaseTop(canvas, figure);
    } else if (slot == GarmentSlot.bottom) {
      paintBaseBottom(canvas, figure);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_GarmentPainter old) =>
      old.spec != spec ||
      old.slot != slot ||
      old.figure != figure ||
      old.skin != skin;
}
