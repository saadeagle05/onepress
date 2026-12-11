import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:go_router/go_router.dart';

import '../l10n/app_localizations.dart';
import 'theme.dart';
import 'tokens.dart';

/// Motion tokens. Every animation in OnePress uses these values.
abstract final class OPMotion {
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration medium = Duration(milliseconds: 250);

  /// The longest entrance animation. Nothing makes the shopper wait longer
  /// than this to see content.
  static const Duration slow = Duration(milliseconds: 300);

  /// Things arriving decelerate into place.
  static const Curve enter = Curves.easeOutCubic;

  /// Things leaving accelerate away.
  static const Curve exit = Curves.easeInCubic;

  /// Soft spring with a small overshoot (~8%), for pieces settling on the model.
  static const Curve spring = SoftSpringCurve();
  static const Duration springDuration = Duration(milliseconds: 600);

  /// How long a picture layer on the model takes to fade in or out.
  static const Duration layerFade = Duration(milliseconds: 200);

  /// Distance for the fade-plus-slide entrance.
  static const double slideDistance = 12;

  /// Delay between items in a staggered list.
  static const Duration stagger = Duration(milliseconds: 45);

  /// Minimum time skeletons show. Zero: skeletons only appear while data is
  /// really loading, and content shows the moment it arrives.
  static const Duration shimmerHold = Duration.zero;

  /// How often a reveal that hasn't started re-checks whether it is on
  /// screen, in case every scroll and layout signal was missed. Content on
  /// screen is never hidden for longer than this.
  static const Duration revealFallback = Duration(milliseconds: 500);

  /// True when the user asked the OS to reduce motion. In that case only
  /// fades are used: no slides, lifts, scales or springs.
  static bool reduced(BuildContext context) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;
}

/// An underdamped spring expressed as a [Curve], so it can be used with
/// implicit animations (`AnimatedScale`, `AnimatedSlide`, ...).
///
/// Use it with [OPMotion.springDuration]. The curve overshoots slightly, so
/// don't use it for opacity.
class SoftSpringCurve extends Curve {
  const SoftSpringCurve({
    this.mass = 1,
    this.stiffness = 260,
    this.damping = 20,
    this.seconds = 0.6,
  });

  final double mass;
  final double stiffness;
  final double damping;

  /// Simulated time mapped onto t = 0..1.
  final double seconds;

  @override
  double transformInternal(double t) {
    final simulation = SpringSimulation(
      SpringDescription(mass: mass, stiffness: stiffness, damping: damping),
      0,
      1,
      0,
    );
    return simulation.x(t * seconds);
  }
}

// ---------------------------------------------------------------------------
// Page transitions
// ---------------------------------------------------------------------------

/// Builds a go_router page that fades in while sliding up 12px.
/// With reduced motion, it only fades.
CustomTransitionPage<void> fadeSlidePage(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    name: state.name,
    arguments: state.extra,
    restorationId: state.pageKey.value,
    transitionDuration: OPMotion.slow,
    reverseTransitionDuration: OPMotion.medium,
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: OPMotion.enter,
        reverseCurve: OPMotion.exit,
      );
      if (OPMotion.reduced(context)) {
        return FadeTransition(opacity: curved, child: child);
      }
      return FadeTransition(
        opacity: curved,
        child: _SlideUp(
          animation: curved,
          distance: OPMotion.slideDistance,
          child: child,
        ),
      );
    },
  );
}

class _SlideUp extends AnimatedWidget {
  const _SlideUp({
    required Animation<double> animation,
    required this.distance,
    required this.child,
  }) : super(listenable: animation);

  final double distance;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final value = (listenable as Animation<double>).value;
    return Transform.translate(
      offset: Offset(0, distance * (1 - value)),
      child: child,
    );
  }
}

// ---------------------------------------------------------------------------
// Viewport-aware reveal (shared by FadeSlideIn and RevealOnScroll)
// ---------------------------------------------------------------------------

/// Starts an entrance animation the moment its widget is on screen.
///
/// Visibility is checked:
///  * on the first frame after layout (and the frame after that, in case the
///    window had no size yet on the very first web frame),
///  * whenever any ancestor scrollable scrolls, and when scrolling ends,
///  * when the window is resized,
///  * when the page's route transition finishes,
///  * whenever the widget is rebuilt with new settings.
///
/// Anything already on screen when a page opens starts straight away.
/// Content that was scrolled past without being caught (a fast fling, a drag
/// of the scrollbar, a page opened already scrolled down) is shown at once,
/// with no animation. As a last resort, a hidden reveal re-checks every
/// [OPMotion.revealFallback], so content on screen can never stay invisible.
/// With reduced motion, or when tickers are muted, the content is shown at
/// once.
/// Where a revealing widget is relative to what the shopper can see.
enum _Placement { onScreen, passed, ahead, unknown }

mixin _ViewportRevealMixin<T extends StatefulWidget>
    on State<T>, TickerProviderStateMixin<T>
    implements WidgetsBindingObserver {
  late final AnimationController controller = AnimationController(
    vsync: this,
    duration: revealDuration,
  );
  late final CurvedAnimation curved = CurvedAnimation(
    parent: controller,
    curve: revealCurve,
  );

  Duration get revealDuration;
  Curve get revealCurve;
  Duration get revealDelay;

  /// False for plain fade-ins that should start as soon as they are built.
  bool get waitUntilVisible => true;

  final List<ScrollPosition> _positions = [];
  Animation<double>? _routeAnimation;
  Timer? _delayTimer;
  Timer? _fallbackTimer;
  bool _triggered = false;
  bool _checkPending = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (!waitUntilVisible) {
      _trigger();
    } else {
      _scheduleCheck();
      // Safety net: whatever happens with scrolling, keep checking, so
      // content on screen always shows.
      _fallbackTimer = Timer.periodic(OPMotion.revealFallback, (_) {
        if (mounted && !_triggered) _check();
      });
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (OPMotion.reduced(context)) {
      // Reduced motion: no animation, just the content.
      _finishNow();
      return;
    }
    if (_triggered) return;
    _listenToScrollables();
    _listenToRoute();
    _scheduleCheck();
  }

  /// Call from didUpdateWidget: the layout may have moved us into view.
  void revealWidgetUpdated() {
    if (!_triggered) _scheduleCheck();
  }

  // --- listeners -----------------------------------------------------------

  void _listenToScrollables() {
    // Registers a dependency, so didChangeDependencies runs again if the
    // nearest scrollable changes.
    Scrollable.maybeOf(context);
    final positions = <ScrollPosition>[];
    context.visitAncestorElements((element) {
      if (element is StatefulElement && element.state is ScrollableState) {
        positions.add((element.state as ScrollableState).position);
      }
      return true;
    });
    if (listEquals(positions, _positions)) return;
    _removeScrollListeners();
    for (final position in positions) {
      position.addListener(_scheduleCheck);
      position.isScrollingNotifier.addListener(_scheduleCheck);
    }
    _positions.addAll(positions);
  }

  void _removeScrollListeners() {
    for (final position in _positions) {
      position.removeListener(_scheduleCheck);
      position.isScrollingNotifier.removeListener(_scheduleCheck);
    }
    _positions.clear();
  }

  void _listenToRoute() {
    final animation = ModalRoute.of(context)?.animation;
    if (animation == _routeAnimation) return;
    _routeAnimation?.removeStatusListener(_onRouteStatus);
    _routeAnimation = animation;
    _routeAnimation?.addStatusListener(_onRouteStatus);
  }

  void _onRouteStatus(AnimationStatus status) {
    if (status.isCompleted) _scheduleCheck();
  }

  void _detachAll() {
    _removeScrollListeners();
    _routeAnimation?.removeStatusListener(_onRouteStatus);
    _routeAnimation = null;
  }

  @override
  void didChangeMetrics() {
    // Window resized (or rotated): things may have moved into view.
    if (!_triggered) _scheduleCheck();
  }

  // --- visibility ----------------------------------------------------------

  /// Checks after the next layout. Scroll listeners fire before the frame is
  /// laid out, when positions on screen are still the old ones; checking
  /// then misses content that a fast scroll jumps over.
  void _scheduleCheck() {
    if (_triggered || _checkPending) return;
    _checkPending = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkPending = false;
      if (!mounted || _triggered) return;
      if (!_check()) {
        // On the very first web frame the window can still be 0x0. One more
        // frame later, layout and size are always final.
        WidgetsBinding.instance.addPostFrameCallback((_) => _check());
        WidgetsBinding.instance.ensureVisualUpdate();
      }
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  /// Starts the reveal if any part of this widget is inside the window and
  /// inside every scrollable that contains it. Returns true once triggered.
  bool _check() {
    if (!mounted) return false;
    if (_triggered) return true;
    switch (_whereIsIt()) {
      case _Placement.onScreen:
        _trigger();
        return true;
      case _Placement.passed:
        // Scrolled past before it could animate: just show it.
        _finishNow();
        return true;
      case _Placement.ahead:
      case _Placement.unknown:
        return false;
    }
  }

  _Placement _whereIsIt() {
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) {
      return _Placement.unknown;
    }
    // Zero-sized content has nothing to hide; show it.
    if (box.size.isEmpty) return _Placement.onScreen;

    final view = View.maybeOf(context);
    if (view == null) return _Placement.onScreen;
    final window = view.physicalSize / view.devicePixelRatio;
    if (window.isEmpty) return _Placement.unknown;

    var visible = Offset.zero & window;
    for (final position in _positions) {
      final scrollContext = position.context.notificationContext;
      final viewport = scrollContext?.findRenderObject();
      if (viewport is RenderBox && viewport.attached && viewport.hasSize) {
        visible = visible.intersect(_globalRect(viewport));
      }
    }
    final rect = _globalRect(box);
    final overlap = rect.intersect(visible);
    if (overlap.width > 0 && overlap.height > 0) return _Placement.onScreen;
    // Entirely above or before the visible area: the shopper has scrolled
    // past it.
    if (rect.bottom <= visible.top || rect.right <= visible.left) {
      return _Placement.passed;
    }
    return _Placement.ahead;
  }

  static Rect _globalRect(RenderBox box) => MatrixUtils.transformRect(
    box.getTransformTo(null),
    Offset.zero & box.size,
  );

  // --- starting ------------------------------------------------------------

  void _trigger() {
    if (_triggered) return;
    // Muted tickers (a page kept offstage, a paused tab) can't animate.
    if (!TickerMode.valuesOf(context).enabled) {
      _finishNow();
      return;
    }
    _triggered = true;
    _fallbackTimer?.cancel();
    _detachAll();
    if (revealDelay == Duration.zero) {
      controller.forward();
    } else {
      _delayTimer = Timer(revealDelay, () {
        if (mounted) controller.forward();
      });
    }
  }

  void _finishNow() {
    _triggered = true;
    _delayTimer?.cancel();
    _fallbackTimer?.cancel();
    _detachAll();
    controller.value = 1;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _delayTimer?.cancel();
    _fallbackTimer?.cancel();
    _detachAll();
    curved.dispose();
    controller.dispose();
    super.dispose();
  }

  /// Fade plus slide from [offset]. Screen readers always see the content,
  /// even before it has faded in.
  Widget buildReveal(Offset offset, Widget child) {
    if (OPMotion.reduced(context)) return child;
    return FadeTransition(
      opacity: curved,
      alwaysIncludeSemantics: true,
      child: AnimatedBuilder(
        animation: curved,
        child: child,
        builder: (context, child) => Transform.translate(
          offset: offset * (1 - curved.value),
          child: child,
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// FadeSlideIn
// ---------------------------------------------------------------------------

/// Fades its child in while sliding it from [offset] to its resting place.
///
/// The animation starts as soon as the child is on screen (immediately, for
/// anything visible when the page opens) and [delay] counts from then. Set
/// [waitUntilVisible] to false to start the moment it is built instead.
class FadeSlideIn extends StatefulWidget {
  const FadeSlideIn({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = OPMotion.slow,
    this.offset = const Offset(0, OPMotion.slideDistance),
    this.curve = OPMotion.enter,
    this.waitUntilVisible = true,
  });

  final Widget child;
  final Duration delay;
  final Duration duration;

  /// Starting offset in logical pixels.
  final Offset offset;
  final Curve curve;
  final bool waitUntilVisible;

  @override
  State<FadeSlideIn> createState() => _FadeSlideInState();
}

class _FadeSlideInState extends State<FadeSlideIn>
    with
        TickerProviderStateMixin,
        WidgetsBindingObserver,
        _ViewportRevealMixin<FadeSlideIn> {
  @override
  Duration get revealDuration => widget.duration;
  @override
  Curve get revealCurve => widget.curve;
  @override
  Duration get revealDelay => widget.delay;
  @override
  bool get waitUntilVisible => widget.waitUntilVisible;

  @override
  void didUpdateWidget(covariant FadeSlideIn oldWidget) {
    super.didUpdateWidget(oldWidget);
    revealWidgetUpdated();
  }

  @override
  Widget build(BuildContext context) =>
      buildReveal(widget.offset, widget.child);
}

// ---------------------------------------------------------------------------
// StaggeredList
// ---------------------------------------------------------------------------

/// Lays out [children] in a column (or row) and reveals them one after another.
class StaggeredList extends StatelessWidget {
  const StaggeredList({
    super.key,
    required this.children,
    this.direction = Axis.vertical,
    this.spacing = 0,
    this.step = OPMotion.stagger,
    this.initialDelay = Duration.zero,
    this.crossAxisAlignment = CrossAxisAlignment.stretch,
    this.mainAxisSize = MainAxisSize.min,
    this.maxStaggered = 12,
  });

  final List<Widget> children;
  final Axis direction;
  final double spacing;
  final Duration step;
  final Duration initialDelay;
  final CrossAxisAlignment crossAxisAlignment;
  final MainAxisSize mainAxisSize;

  /// Items after this index all appear together, so long lists never feel slow.
  final int maxStaggered;

  /// Delay for item [index]. Useful for staggering grid or sliver items that
  /// are built elsewhere.
  static Duration delayFor(
    int index, {
    Duration step = OPMotion.stagger,
    Duration initialDelay = Duration.zero,
    int maxStaggered = 12,
  }) => initialDelay + step * math.min(index, maxStaggered);

  @override
  Widget build(BuildContext context) {
    return Flex(
      direction: direction,
      spacing: spacing,
      mainAxisSize: mainAxisSize,
      crossAxisAlignment: crossAxisAlignment,
      children: [
        for (var i = 0; i < children.length; i++)
          FadeSlideIn(
            delay: delayFor(
              i,
              step: step,
              initialDelay: initialDelay,
              maxStaggered: maxStaggered,
            ),
            offset: direction == Axis.vertical
                ? const Offset(0, OPMotion.slideDistance)
                : const Offset(OPMotion.slideDistance, 0),
            child: children[i],
          ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// HoverLift
// ---------------------------------------------------------------------------

/// Raises its child a few pixels and deepens its shadow on mouse hover.
class HoverLift extends StatefulWidget {
  const HoverLift({
    super.key,
    required this.child,
    this.lift = 4,
    this.borderRadius = OPRadius.cardAll,
    this.showShadow = true,
    this.enabled = true,
    this.cursor = SystemMouseCursors.click,
    this.onHoverChanged,
  });

  final Widget child;
  final double lift;
  final BorderRadius borderRadius;
  final bool showShadow;
  final bool enabled;
  final MouseCursor cursor;
  final ValueChanged<bool>? onHoverChanged;

  @override
  State<HoverLift> createState() => _HoverLiftState();
}

class _HoverLiftState extends State<HoverLift> {
  bool _hovered = false;

  void _setHovered(bool value) {
    if (!widget.enabled || value == _hovered) return;
    setState(() => _hovered = value);
    widget.onHoverChanged?.call(value);
  }

  @override
  Widget build(BuildContext context) {
    final reduced = OPMotion.reduced(context);
    final target = _hovered && widget.enabled ? 1.0 : 0.0;

    return MouseRegion(
      cursor: widget.enabled ? widget.cursor : MouseCursor.defer,
      onEnter: (_) => _setHovered(true),
      onExit: (_) => _setHovered(false),
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: target),
        duration: OPMotion.medium,
        curve: OPMotion.enter,
        child: widget.child,
        builder: (context, t, child) {
          Widget result = child!;
          if (widget.showShadow) {
            result = DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: widget.borderRadius,
                boxShadow: OPShadows.lift(t),
              ),
              child: result,
            );
          }
          if (!reduced) {
            result = Transform.translate(
              offset: Offset(0, -widget.lift * t),
              child: result,
            );
          }
          return result;
        },
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// PressScale
// ---------------------------------------------------------------------------

/// Shrinks its child slightly while pressed. It only listens to pointers, so
/// it never steals taps from the buttons inside it.
class PressScale extends StatefulWidget {
  const PressScale({
    super.key,
    required this.child,
    this.scale = 0.97,
    this.enabled = true,
  });

  final Widget child;
  final double scale;
  final bool enabled;

  @override
  State<PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<PressScale> {
  bool _pressed = false;

  void _set(bool value) {
    if (!widget.enabled || value == _pressed) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final reduced = OPMotion.reduced(context);
    return Listener(
      onPointerDown: (_) => _set(true),
      onPointerUp: (_) => _set(false),
      onPointerCancel: (_) => _set(false),
      child: AnimatedScale(
        scale: _pressed && !reduced ? widget.scale : 1,
        duration: OPMotion.fast,
        curve: _pressed ? OPMotion.enter : OPMotion.spring,
        child: widget.child,
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Shimmer
// ---------------------------------------------------------------------------

/// Loading state for skeleton shapes. It breathes softly between two flat
/// tones (no gradient sweep, in keeping with the flat visual language).
class Shimmer extends StatefulWidget {
  const Shimmer({super.key, required this.child, this.enabled = true});

  final Widget child;
  final bool enabled;

  @override
  State<Shimmer> createState() => _ShimmerState();
}

class _ShimmerState extends State<Shimmer> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );
  late final Animation<double> _opacity = Tween<double>(
    begin: 0.5,
    end: 1,
  ).chain(CurveTween(curve: Curves.easeInOut)).animate(_controller);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(covariant Shimmer oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  void _sync() {
    final shouldRun = widget.enabled && !OPMotion.reduced(context);
    if (shouldRun && !_controller.isAnimating) {
      _controller.repeat(reverse: true);
    } else if (!shouldRun && _controller.isAnimating) {
      _controller.stop();
      _controller.value = 0.6;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      // In the shopper's language; English only where there are no
      // translations (some widget tests).
      label:
          Localizations.of<AppLocalizations>(
            context,
            AppLocalizations,
          )?.commonLoading ??
          'Loading',
      liveRegion: true,
      child: ExcludeSemantics(
        child: FadeTransition(opacity: _opacity, child: widget.child),
      ),
    );
  }
}

/// A flat placeholder block, used inside [Shimmer].
class SkeletonBox extends StatelessWidget {
  const SkeletonBox({
    super.key,
    this.width,
    this.height = 14,
    this.radius = 10,
  });

  final double? width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: context.op.border,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

/// Shows a shimmering [placeholder] while [loading] is true, then quickly
/// crossfades to [child]. [hold] can force a minimum placeholder time; it is
/// zero by default, so skeletons only show during real loading.
class ShimmerReveal extends StatefulWidget {
  const ShimmerReveal({
    super.key,
    required this.placeholder,
    required this.child,
    this.loading,
    this.hold = OPMotion.shimmerHold,
  });

  final Widget placeholder;
  final Widget child;
  final bool? loading;
  final Duration hold;

  @override
  State<ShimmerReveal> createState() => _ShimmerRevealState();
}

class _ShimmerRevealState extends State<ShimmerReveal> {
  /// Only true when a minimum [ShimmerReveal.hold] was asked for. By default
  /// the content shows as soon as it is there.
  late bool _holding = widget.hold > Duration.zero;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    if (_holding) {
      _timer = Timer(widget.hold, () {
        if (mounted) setState(() => _holding = false);
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final showPlaceholder = _holding || (widget.loading ?? false);
    return AnimatedSwitcher(
      duration: OPMotion.fast,
      switchInCurve: OPMotion.enter,
      switchOutCurve: OPMotion.exit,
      layoutBuilder: (current, previous) => Stack(
        alignment: Alignment.topCenter,
        children: [...previous, ?current],
      ),
      child: showPlaceholder
          ? KeyedSubtree(
              key: const ValueKey('placeholder'),
              child: Shimmer(child: widget.placeholder),
            )
          : KeyedSubtree(key: const ValueKey('content'), child: widget.child),
    );
  }
}

// ---------------------------------------------------------------------------
// AnimatedCounter
// ---------------------------------------------------------------------------

/// A number that counts up or down to [value] whenever it changes.
/// Defaults to lira price formatting with tabular figures so it never jitters.
class AnimatedCounter extends StatelessWidget {
  const AnimatedCounter({
    super.key,
    required this.value,
    this.format = OPFormat.price,
    this.style,
    this.duration = OPMotion.slow,
    this.textAlign,
    this.semanticsPrefix,
  });

  final double value;
  final String Function(num value) format;
  final TextStyle? style;
  final Duration duration;
  final TextAlign? textAlign;

  /// Read before the value by screen readers, e.g. "Total".
  final String? semanticsPrefix;

  @override
  Widget build(BuildContext context) {
    final reduced = OPMotion.reduced(context);
    final wholeTarget = value == value.roundToDouble();
    final base = style ?? DefaultTextStyle.of(context).style;
    final finalLabel = format(value);

    return Semantics(
      label: semanticsPrefix == null
          ? finalLabel
          : '$semanticsPrefix $finalLabel',
      excludeSemantics: true,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: value, end: value),
        duration: reduced ? Duration.zero : duration,
        curve: OPMotion.enter,
        builder: (context, current, _) {
          // While counting toward a whole amount, show whole numbers so the
          // decimals don't flicker.
          final shown = wholeTarget ? current.roundToDouble() : current;
          return Text(
            format(shown),
            textAlign: textAlign,
            style: base.copyWith(
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          );
        },
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// RevealOnScroll
// ---------------------------------------------------------------------------

/// Fades and slides its child in the first time it is on screen, rather than
/// when it is built (slivers build items before they are on screen).
/// Sections already in view when the page opens reveal straight away.
class RevealOnScroll extends StatefulWidget {
  const RevealOnScroll({
    super.key,
    required this.child,
    this.offset = const Offset(0, 16),
    this.delay = Duration.zero,
  });

  final Widget child;
  final Offset offset;
  final Duration delay;

  @override
  State<RevealOnScroll> createState() => _RevealOnScrollState();
}

class _RevealOnScrollState extends State<RevealOnScroll>
    with
        TickerProviderStateMixin,
        WidgetsBindingObserver,
        _ViewportRevealMixin<RevealOnScroll> {
  @override
  Duration get revealDuration => OPMotion.slow;
  @override
  Curve get revealCurve => OPMotion.enter;
  @override
  Duration get revealDelay => widget.delay;

  @override
  void didUpdateWidget(covariant RevealOnScroll oldWidget) {
    super.didUpdateWidget(oldWidget);
    revealWidgetUpdated();
  }

  @override
  Widget build(BuildContext context) =>
      buildReveal(widget.offset, widget.child);
}

// ---------------------------------------------------------------------------
// Floating
// ---------------------------------------------------------------------------

/// Gently bobs its child up and down forever, like it is breathing.
/// Stays still when the user asked for reduced motion.
class Floating extends StatefulWidget {
  const Floating({
    super.key,
    required this.child,
    this.distance = 6,
    this.period = const Duration(milliseconds: 3600),
  });

  final Widget child;
  final double distance;
  final Duration period;

  @override
  State<Floating> createState() => _FloatingState();
}

class _FloatingState extends State<Floating>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.period,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (OPMotion.reduced(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) => Transform.translate(
        offset: Offset(
          0,
          -widget.distance *
              (0.5 - 0.5 * math.cos(_controller.value * 2 * math.pi)),
        ),
        child: child,
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// WordReveal
// ---------------------------------------------------------------------------

/// A headline whose words rise into place one after another.
/// Screen readers hear the whole sentence once.
class WordReveal extends StatelessWidget {
  const WordReveal(
    this.text, {
    super.key,
    required this.style,
    this.delay = Duration.zero,
    this.step = const Duration(milliseconds: 40),
  });

  final String text;
  final TextStyle style;
  final Duration delay;
  final Duration step;

  @override
  Widget build(BuildContext context) {
    final words = text.split(' ');
    return Semantics(
      header: true,
      label: text,
      excludeSemantics: true,
      child: Wrap(
        children: [
          for (var i = 0; i < words.length; i++)
            ClipRect(
              child: FadeSlideIn(
                delay: delay + step * i,
                duration: OPMotion.slow,
                offset: Offset(0, (style.fontSize ?? 32) * 0.6),
                child: Text(
                  i == words.length - 1 ? words[i] : '${words[i]} ',
                  style: style,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
