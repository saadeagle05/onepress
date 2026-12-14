import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:flutter/widgets.dart';
import 'package:web/web.dart' as web;

import '../../../app/motion.dart';
import 'model3d.dart';

// ---------------------------------------------------------------- interop --

@JS('OnePress3D')
external _Api? get _api;

extension type _Api._(JSObject _) implements JSObject {
  external bool supported();
  external _Viewer create(web.HTMLElement el, JSObject opts);
}

extension type _Viewer._(JSObject _) implements JSObject {
  external void update(JSString look);
  external void cue(JSString name);
  external void dragBy(JSNumber fraction);
  external void release();
  external void setReduceMotion(JSBoolean on);
  external void dispose();
}

/// Where the GLBs are served (Flutter puts assets under `assets/`).
const _modelBase = 'assets/assets/models/';

/// Change this whenever the viewer or the models are rebuilt. The site lets
/// browsers keep .js and .glb files for a week, so a new value gives them
/// new addresses and visitors get the new 3D model straight away.
const _model3dVersion = '2026-12-14b';

bool? _webgl;

/// Whether the browser has WebGL, checked without downloading the viewer.
bool webglSupported() => _webgl ??= () {
  try {
    final canvas = web.HTMLCanvasElement();
    return canvas.getContext('webgl2') != null ||
        canvas.getContext('webgl') != null;
  } catch (_) {
    return false;
  }
}();

Future<_Api?>? _loading;

/// Loads `web/model3d/viewer.js` once, on first use.
Future<_Api?> _loadViewer() => _loading ??= () async {
  if (_api != null) return _api;
  final done = Completer<_Api?>();
  final script = web.HTMLScriptElement()
    ..src = 'model3d/viewer.js?v=$_model3dVersion'
    ..async = true;
  script.onload = ((web.Event _) => done.complete(_api)).toJS;
  script.onerror = ((web.Event _) => done.complete(null)).toJS;
  web.document.head!.append(script);
  return done.future;
}();

// ----------------------------------------------------------------- widget --

class Model3DCanvas extends StatefulWidget {
  const Model3DCanvas({
    super.key,
    required this.look,
    required this.bounce,
    required this.reduceMotion,
    required this.aspectRatio,
    required this.fallback,
  });

  final String look;
  final Object? bounce;
  final bool reduceMotion;
  final double aspectRatio;
  final Widget fallback;

  @override
  State<Model3DCanvas> createState() => _Model3DCanvasState();
}

enum _Status { loading, ready, failed }

class _Model3DCanvasState extends State<Model3DCanvas> {
  _Viewer? _viewer;
  _Status _status = _Status.loading;
  double _dragWidth = 300;

  void _onElement(Object element) async {
    final el = element as web.HTMLElement;
    el.style
      ..width = '100%'
      ..height = '100%'
      // Flutter handles the gestures (so the page still scrolls on phones)
      // and passes horizontal drags on with dragBy.
      ..pointerEvents = 'none';
    final api = await _loadViewer();
    if (!mounted) return;
    if (api == null || !api.supported()) {
      setState(() => _status = _Status.failed);
      return;
    }
    final opts = JSObject()
      ..['base'] = _modelBase.toJS
      ..['version'] = _model3dVersion.toJS
      ..['reduceMotion'] = widget.reduceMotion.toJS
      ..['interactive'] = false.toJS
      ..['onEvent'] = ((JSString e) => _onEvent(e.toDart)).toJS;
    final viewer = _viewer = api.create(el, opts);
    viewer.update(widget.look.toJS);
  }

  void _onEvent(String event) {
    if (!mounted) return;
    if (event == 'ready') {
      Model3D.active.value = true;
      setState(() => _status = _Status.ready);
    } else if (event.startsWith('error')) {
      setState(() => _status = _Status.failed);
    }
  }

  @override
  void didUpdateWidget(covariant Model3DCanvas old) {
    super.didUpdateWidget(old);
    final viewer = _viewer;
    if (viewer == null) return;
    if (old.look != widget.look) viewer.update(widget.look.toJS);
    if (old.reduceMotion != widget.reduceMotion) {
      viewer.setReduceMotion(widget.reduceMotion.toJS);
    }
    if (old.bounce != widget.bounce && widget.bounce != null) {
      viewer.cue('turn'.toJS);
    }
  }

  @override
  void dispose() {
    _viewer?.dispose();
    _viewer = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_status == _Status.failed) return widget.fallback;
    final ready = _status == _Status.ready;
    return LayoutBuilder(
      builder: (context, constraints) {
        _dragWidth = constraints.maxWidth.isFinite ? constraints.maxWidth : 300;
        // The 3D model takes all the room it's given (it is wider than the
        // drawn one); without bounds it takes the drawn model's size.
        final fill =
            constraints.hasBoundedWidth && constraints.hasBoundedHeight;
        return Stack(
          alignment: Alignment.center,
          fit: fill ? StackFit.expand : StackFit.passthrough,
          children: [
            // The 2D model holds the space until the 3D one is ready.
            if (fill)
              Center(
                child: AnimatedOpacity(
                  opacity: ready ? 0 : 1,
                  duration: OPMotion.layerFade,
                  child: TickerMode(
                    enabled: !ready,
                    child: IgnorePointer(
                      ignoring: ready,
                      child: widget.fallback,
                    ),
                  ),
                ),
              )
            else
              AnimatedOpacity(
                opacity: ready ? 0 : 1,
                duration: OPMotion.layerFade,
                // Paused once hidden, so its idle motion costs nothing.
                child: TickerMode(
                  enabled: !ready,
                  child: IgnorePointer(ignoring: ready, child: widget.fallback),
                ),
              ),
            Positioned.fill(
              child: AnimatedOpacity(
                opacity: ready ? 1 : 0,
                duration: OPMotion.layerFade,
                child: GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onHorizontalDragUpdate: (d) =>
                      _viewer?.dragBy((d.delta.dx / _dragWidth).toJS),
                  onHorizontalDragEnd: (_) => _viewer?.release(),
                  onHorizontalDragCancel: () => _viewer?.release(),
                  child: HtmlElementView.fromTagName(
                    tagName: 'div',
                    onElementCreated: _onElement,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
