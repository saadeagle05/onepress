import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/cupertino.dart' show CupertinoLocalizations;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:go_router/go_router.dart';

import 'app/arabic_font.dart';
import 'app/motion.dart';
import 'app/router.dart';
import 'app/site_shell.dart';
import 'app/theme.dart';
import 'data/account_sync.dart';
import 'data/auth.dart';
import 'data/local_store.dart';
import 'data/preferences.dart';
import 'data/providers.dart';
import 'data/site_content.dart';
import 'firebase_options.dart';
import 'l10n/app_localizations.dart';
import 'l10n/fallback_localizations.dart';

/// Keeps the web accessibility tree switched on for the life of the app.
// ignore: unused_element
SemanticsHandle? _semanticsHandle;

Future<void> main() async {
  // Clean URLs on the web: /product/p01 instead of /#/product/p01.
  usePathUrlStrategy();
  WidgetsFlutterBinding.ensureInitialized();
  // Connects to the OnePress Firebase project (onepress-1e688).
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  // `--dart-define=USE_FIREBASE_EMULATOR=true` talks to the local emulators
  // (`firebase emulators:start`) instead of the real project.
  if (const bool.fromEnvironment('USE_FIREBASE_EMULATOR')) {
    FirebaseFirestore.instance.useFirestoreEmulator('127.0.0.1', 8085);
  }
  // On the web, Flutter only builds the accessibility tree after a screen
  // reader asks for it. Build it from the start so screen readers, browser
  // find-in-page tools and automated accessibility checks all see the page.
  if (kIsWeb) _semanticsHandle = SemanticsBinding.instance.ensureSemantics();
  // Saved items, looks, settings and sign-in survive a reload. Watched, so
  // a signed-in shopper's changes are copied to their account.
  final store = WatchedStore(await LocalStore.open());
  // Arabic letters: needed now for a right-to-left language, otherwise
  // fetched in the background (see ArabicFont).
  final saved = ShopperPreferences.fromJson(store.read(StoreKeys.preferences));
  if (saved.language.isRtl) {
    await ArabicFont.ensureLoaded();
  } else {
    ArabicFont.loadSoon();
  }
  // On phones every page is already in the app: load them now. The web
  // downloads heavy pages on demand instead (see DeferredPage).
  if (!kIsWeb) await loadAllPages();
  runApp(
    ProviderScope(
      overrides: [
        localStoreProvider.overrideWithValue(store),
        // Real accounts (Firebase Authentication). Tests use the mock.
        authBackendProvider.overrideWithValue(FirebaseAuthBackend()),
        // Saved items, looks and settings follow the account (users/<uid>).
        userDataRemoteProvider.overrideWithValue(
          FirestoreUserData(FirebaseFirestore.instance),
        ),
        // What the admin panel publishes (texts, home page, settings…),
        // and the anonymous visit and click counts for its dashboard.
        siteDbProvider.overrideWithValue(FirebaseFirestore.instance),
        analyticsProvider.overrideWithValue(
          FirestoreAnalytics(FirebaseFirestore.instance),
        ),
      ],
      child: const OnePressApp(),
    ),
  );
}

class OnePressApp extends ConsumerStatefulWidget {
  const OnePressApp({super.key});

  @override
  ConsumerState<OnePressApp> createState() => _OnePressAppState();
}

class _OnePressAppState extends ConsumerState<OnePressApp> {
  /// The browser-tab title. Follows the current page.
  late String _title = pageTitleFor(
    lookupAppLocalizations(ref.read(preferencesProvider).language.locale),
    Uri(path: Routes.home),
  );
  AppLanguage? _titleLanguage;
  GoRouter? _router;

  /// Router changes can arrive mid-build, so the title updates after the
  /// frame.
  void _scheduleTitle() =>
      WidgetsBinding.instance.addPostFrameCallback((_) => _updateTitle());

  void _updateTitle() {
    final router = _router;
    if (router == null || !mounted) return;
    final lookup = ref.read(productLookupProvider);
    final title = pageTitleFor(
      lookupAppLocalizations(ref.read(preferencesProvider).language.locale),
      router.routerDelegate.currentConfiguration.uri,
      productTitle: (id) => lookup(id)?.title,
    );
    if (title != _title) setState(() => _title = title);
  }

  @override
  void dispose() {
    _router?.routerDelegate.removeListener(_scheduleTitle);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Keeps a signed-in shopper's data in their account.
    ref.watch(accountSyncProvider);
    final router = ref.watch(routerProvider);
    final themeMode = ref.watch(themeModeProvider);
    final language = ref.watch(preferencesProvider.select((p) => p.language));
    // Texts changed in Admin → Translations, live.
    final overrides =
        ref.watch(textOverridesProvider).value ?? const <String, String>{};
    if (!identical(router, _router)) {
      _router?.routerDelegate.removeListener(_scheduleTitle);
      _router = router..routerDelegate.addListener(_scheduleTitle);
      _scheduleTitle();
    }
    // Switching to Arabic before the background download
    // finished: fetch the font now.
    if (language.isRtl) unawaited(ArabicFont.ensureLoaded());
    // The tab title follows the shopper's language too.
    if (language != _titleLanguage) {
      _titleLanguage = language;
      _scheduleTitle();
    }

    return MaterialApp.router(
      title: _title,
      debugShowCheckedModeBanner: false,
      theme: OPTheme.light,
      darkTheme: OPTheme.dark,
      themeMode: themeMode,
      // The shopper's language. Arabic also turns the layout right to
      // left.
      locale: language.locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: [
        OverridesDelegate(overrides),
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        // Flutter's own labels have no Somali: use English for those. The
        // types are spelt out: inside this list they would become dynamic.
        const FallbackLocalizationsDelegate<MaterialLocalizations>(
          GlobalMaterialLocalizations.delegate,
        ),
        const FallbackLocalizationsDelegate<WidgetsLocalizations>(
          GlobalWidgetsLocalizations.delegate,
        ),
        const FallbackLocalizationsDelegate<CupertinoLocalizations>(
          GlobalCupertinoLocalizations.delegate,
        ),
      ],
      // The dark-mode switch crossfades every colour in the app.
      themeAnimationDuration: OPMotion.slow,
      themeAnimationCurve: OPMotion.enter,
      scrollBehavior: const OPScrollBehavior(),
      routerConfig: router,
      builder: (context, child) =>
          SiteGate(router: router, child: child ?? const SizedBox.shrink()),
    );
  }
}
