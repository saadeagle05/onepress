import 'dart:async';

import 'package:flutter/services.dart';

/// Noto Sans Arabic, for Arabic, Dari and Pashto text.
///
/// It is about 1 MB, and the web downloads every font in pubspec's `fonts:`
/// before showing anything. So it is a plain asset instead, loaded here:
/// before the first frame when the shopper reads a right-to-left language,
/// otherwise in the background once the first page is up (the language
/// picker writes each language in its own script). Every text style already
/// falls back to this family, and text re-lays itself out once it arrives.
abstract final class ArabicFont {
  static const family = 'NotoSansArabic';

  static const _files = [
    'assets/fonts/NotoSansArabic-Regular.ttf',
    'assets/fonts/NotoSansArabic-Medium.ttf',
    'assets/fonts/NotoSansArabic-SemiBold.ttf',
    'assets/fonts/NotoSansArabic-Bold.ttf',
  ];

  static Future<void>? _loading;

  /// Loads the font once; later calls return the same future. Never throws:
  /// without it, the browser's own Arabic font is used.
  static Future<void> ensureLoaded() => _loading ??= _load();

  static Future<void> _load() async {
    try {
      final loader = FontLoader(family);
      for (final file in _files) {
        loader.addFont(rootBundle.load(file));
      }
      await loader.load();
    } catch (_) {
      // Fall back to the browser's font rather than fail.
    }
  }

  /// Starts loading in the background, after the first page has had time
  /// to show.
  static void loadSoon() =>
      Timer(const Duration(seconds: 2), () => unawaited(ensureLoaded()));
}
