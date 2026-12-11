import 'dart:typed_data';

/// A file the admin picked.
class PickedFile {
  const PickedFile(this.name, this.bytes);
  final String name;
  final Uint8List bytes;
}

Future<void> downloadBytes(String name, Uint8List bytes, String mime) async {}

Future<List<PickedFile>> pickFiles({
  String accept = '*/*',
  bool multiple = false,
}) async => const [];

/// The picture re-encoded as WebP, at most [maxSide] pixels on its longest
/// side. Null if the browser can't read it.
Future<Uint8List?> toWebp(Uint8List bytes, {int maxSide = 1600}) async => null;
