// The app on the built-in demo catalogue, without Firebase, for screenshots
// and trying the Outfit Builder before the real catalogue is in Firestore.
//
//   flutter build web -t tool/screenshots/demo_main.dart -o build/demo_web
//   python3 tool/serve_web.py 8090 build/demo_web
//
// The page address can set up the model before the app starts:
//   /outfit?pieces=p49,p12,p13&figure=woman&tone=deep&hair=bob
//          &hairColour=blonde&hijab=1&hijabColour=sage&sunglasses=1
//          &jewellery=1&theme=dark&lang=ar
// Each visit starts fresh (nothing is kept between visits).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:onepress/app/arabic_font.dart';
import 'package:onepress/app/router.dart';
import 'package:onepress/data/local_store.dart';
import 'package:onepress/data/preferences.dart';
import 'package:onepress/main.dart';
import 'package:onepress/services/product_service.dart';

import '../../test/support/sample_product_service.dart';

Future<void> main() async {
  usePathUrlStrategy();
  WidgetsFlutterBinding.ensureInitialized();
  // ignore: invalid_use_of_visible_for_testing_member
  debugProductServiceOverride = SampleProductService();

  final q = Uri.base.queryParameters;
  final store = MemoryStore();
  final lang = AppLanguage.values
      .where((l) => l.name == q['lang'] || l.code == q['lang'])
      .firstOrNull;
  if (lang != null) {
    store.write(StoreKeys.preferences, {'language': lang.name});
    if (lang.isRtl) await ArabicFont.ensureLoaded();
  }
  if (q['theme'] != null) store.write(StoreKeys.theme, q['theme']);
  if (q.containsKey('pieces') || q.containsKey('figure')) {
    store.write(StoreKeys.outfit, {
      'pieces': (q['pieces'] ?? '').split(',').where((s) => s.isNotEmpty).toList(),
      'figure': q['figure'] ?? 'woman',
      'skinTone': q['tone'] ?? 'medium',
      'styling': {
        'hairColour': q['hairColour'] ?? 'brunette',
        'hairStyle': switch (q['hair']) {
          'bob' || 'medium' => 'alternate',
          _ => 'signature',
        },
        'sunglasses': q['sunglasses'] == '1',
        'jewellery': q['jewellery'] == '1',
        'hijab': q['hijab'] == '1',
        'hijabColour': q['hijabColour'] ?? 'sand',
      },
    });
  }
  await loadAllPages();
  runApp(
    ProviderScope(
      overrides: [localStoreProvider.overrideWithValue(store)],
      child: const OnePressApp(),
    ),
  );
}
