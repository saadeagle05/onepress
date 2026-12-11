import 'dart:async';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

/// A file the admin picked.
class PickedFile {
  const PickedFile(this.name, this.bytes);
  final String name;
  final Uint8List bytes;
}

Future<void> downloadBytes(String name, Uint8List bytes, String mime) async {
  final blob = web.Blob([bytes.toJS].toJS, web.BlobPropertyBag(type: mime));
  final url = web.URL.createObjectURL(blob);
  final a = web.document.createElement('a') as web.HTMLAnchorElement
    ..href = url
    ..download = name;
  web.document.body!.append(a);
  a.click();
  a.remove();
  Timer(const Duration(seconds: 5), () => web.URL.revokeObjectURL(url));
}

Future<List<PickedFile>> pickFiles({
  String accept = '*/*',
  bool multiple = false,
}) {
  final done = Completer<List<PickedFile>>();
  final input = web.document.createElement('input') as web.HTMLInputElement
    ..type = 'file'
    ..accept = accept
    ..multiple = multiple;
  Future<void> read() async {
    final files = input.files;
    final out = <PickedFile>[];
    if (files != null) {
      for (var i = 0; i < files.length; i++) {
        final f = files.item(i)!;
        final buffer = await f.arrayBuffer().toDart;
        out.add(PickedFile(f.name, buffer.toDart.asUint8List()));
      }
    }
    if (!done.isCompleted) done.complete(out);
  }

  // Browser callbacks must return nothing: start the reading and return.
  input.addEventListener(
    'change',
    ((web.Event _) {
      unawaited(read());
    }).toJS,
  );
  input.addEventListener(
    'cancel',
    ((web.Event _) {
      if (!done.isCompleted) done.complete(const []);
    }).toJS,
  );
  input.click();
  return done.future;
}

/// The picture re-encoded as WebP, at most [maxSide] pixels on its longest
/// side. Null if the browser can't read it.
Future<Uint8List?> toWebp(Uint8List bytes, {int maxSide = 1600}) async {
  final blob = web.Blob([bytes.toJS].toJS);
  final url = web.URL.createObjectURL(blob);
  try {
    final img = web.HTMLImageElement()..src = url;
    await img.decode().toDart;
    final w = img.naturalWidth, h = img.naturalHeight;
    if (w == 0 || h == 0) return null;
    final scale = (maxSide / (w > h ? w : h)).clamp(0.0, 1.0);
    final cw = (w * scale).round(), ch = (h * scale).round();
    final canvas = web.document.createElement('canvas') as web.HTMLCanvasElement
      ..width = cw
      ..height = ch;
    final ctx = canvas.getContext('2d') as web.CanvasRenderingContext2D;
    ctx.drawImage(img, 0, 0, cw.toDouble(), ch.toDouble());
    final out = Completer<web.Blob?>();
    canvas.toBlob(
      ((web.Blob? b) => out.complete(b)).toJS,
      'image/webp',
      0.85.toJS,
    );
    final webp = await out.future;
    if (webp == null || webp.type != 'image/webp') return null;
    final buffer = await webp.arrayBuffer().toDart;
    return buffer.toDart.asUint8List();
  } catch (_) {
    return null;
  } finally {
    web.URL.revokeObjectURL(url);
  }
}
