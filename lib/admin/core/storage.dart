import 'dart:typed_data';

import 'package:firebase_storage/firebase_storage.dart';

import 'files.dart';

/// Uploads a picture to Cloud Storage under `public/<folder>/`, turned into
/// WebP first (smaller, same look). SVG and ICO files are kept as they are.
/// Returns its download link.
Future<String> uploadPicture(PickedFile file, String folder) async {
  final lower = file.name.toLowerCase();
  final keep = lower.endsWith('.svg') || lower.endsWith('.ico');
  Uint8List bytes = file.bytes;
  var ext = lower.split('.').last;
  var type = switch (ext) {
    'svg' => 'image/svg+xml',
    'ico' => 'image/x-icon',
    'png' => 'image/png',
    'webp' => 'image/webp',
    _ => 'image/jpeg',
  };
  if (!keep) {
    final webp = await toWebp(bytes);
    if (webp != null) {
      bytes = webp;
      ext = 'webp';
      type = 'image/webp';
    }
  }
  final base = lower
      .replaceAll(RegExp(r'\.[a-z0-9]+$'), '')
      .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
      .replaceAll(RegExp(r'^-+|-+$'), '');
  final name =
      '${DateTime.now().millisecondsSinceEpoch}-${base.isEmpty ? 'image' : base}.$ext';
  final ref = FirebaseStorage.instance.ref('public/$folder/$name');
  await ref.putData(
    bytes,
    SettableMetadata(
      contentType: type,
      cacheControl: 'public, max-age=31536000',
    ),
  );
  return ref.getDownloadURL();
}
