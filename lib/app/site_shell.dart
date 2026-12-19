import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../data/local_store.dart';
import '../data/preferences.dart';
import '../data/site_content.dart';
import '../l10n/app_localizations.dart';
import '../l10n/overridable_localizations.g.dart';
import '../ui/components/components.dart';
import 'router.dart';
import 'theme.dart';
import 'tokens.dart';

/// The shop's texts with the admin's changes (Admin → Translations) on top.
/// Put first in `localizationsDelegates`, before [AppLocalizations.delegate].
class OverridesDelegate extends LocalizationsDelegate<AppLocalizations> {
  const OverridesDelegate(this.overrides);
  final Map<String, String> overrides;

  @override
  bool isSupported(Locale locale) =>
      AppLocalizations.delegate.isSupported(locale);

  @override
  Future<AppLocalizations> load(Locale locale) {
    final base = lookupAppLocalizations(locale);
    return SynchronousFuture(
      overrides.isEmpty ? base : OverridableLocalizations(base, overrides),
    );
  }

  @override
  bool shouldReload(OverridesDelegate old) =>
      !mapEquals(old.overrides, overrides);
}

/// Wraps every shop page: starts the anonymous visit count, shows the
/// maintenance screen when it's switched on, and the cookie notice. The
/// admin panel (/admin) is left alone.
class SiteGate extends ConsumerStatefulWidget {
  const SiteGate({super.key, required this.router, required this.child});
  final GoRouter router;
  final Widget child;

  @override
  ConsumerState<SiteGate> createState() => _SiteGateState();
}

class _SiteGateState extends ConsumerState<SiteGate> {
  static const _cookieKey = 'cookieNotice';
  bool _started = false;

  bool get _admin => widget.router.routerDelegate.currentConfiguration.uri.path
      .startsWith('/admin');

  @override
  void initState() {
    super.initState();
    widget.router.routerDelegate.addListener(_changed);
  }

  @override
  void dispose() {
    widget.router.routerDelegate.removeListener(_changed);
    super.dispose();
  }

  /// The router reports address changes while it builds: rebuild after.
  void _changed() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    final admin = _admin;
    if (!admin && !_started) {
      _started = true;
      final analytics = ref.read(analyticsProvider);
      final width = MediaQuery.sizeOf(context).width;
      final lang = Localizations.localeOf(context).languageCode;
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => analytics.startSession(width: width, lang: lang),
      );
    }
    final settings = ref.watch(publicSettingsProvider).value ?? const {};
    final lang = ref.watch(preferencesProvider.select((p) => p.language.code));
    final maintenance = settings['maintenance'];
    final closed =
        !admin && maintenance is Map && maintenance['enabled'] == true;
    final cookies = settings['cookies'];
    final store = ref.watch(localStoreProvider);
    // East Africa: ask where the shopper lives before anything else.
    final askCountry =
        askShopCountry &&
        !admin &&
        !closed &&
        ref.watch(preferencesProvider.select((p) => p.country)) == null;
    final showCookies =
        !admin &&
        !closed &&
        !askCountry &&
        // Only in the real app (tests have no database).
        ref.watch(siteDbProvider) != null &&
        !(cookies is Map && cookies['enabled'] == false) &&
        store.read(_cookieKey) != true;
    // Always the same shape, so the pages below are never rebuilt from
    // scratch when the notice or maintenance screen comes and goes.
    return Stack(
      children: [
        Offstage(offstage: closed, child: widget.child),
        if (closed)
          Positioned.fill(
            child: _Maintenance(message: pick(maintenance['message'], lang)),
          ),
        if (askCountry)
          PositionedDirectional(
            start: OPSpace.lg,
            end: OPSpace.lg,
            bottom: OPSpace.lg,
            child: SafeArea(
              child: Align(
                alignment: AlignmentDirectional.bottomStart,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: const CountryPrompt(),
                ),
              ),
            ),
          ),
        if (showCookies)
          PositionedDirectional(
            start: OPSpace.lg,
            end: OPSpace.lg,
            bottom: OPSpace.lg,
            child: SafeArea(
              child: Align(
                alignment: AlignmentDirectional.bottomStart,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: _CookieNotice(
                    text: cookies is Map ? pick(cookies['text'], lang) : '',
                    onOk: () => setState(() => store.write(_cookieKey, true)),
                    onMore: () => widget.router.go(Routes.privacy),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _CookieNotice extends StatelessWidget {
  const _CookieNotice({
    required this.text,
    required this.onOk,
    required this.onMore,
  });
  final String text;
  final VoidCallback onOk;
  final VoidCallback onMore;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Material(
      color: context.op.card,
      elevation: 6,
      borderRadius: OPRadius.cardAll,
      child: Padding(
        padding: const EdgeInsets.all(OPSpace.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              text.isEmpty ? l.siteCookieText : text,
              style: context.text.bodyMedium,
            ),
            const SizedBox(height: OPSpace.md),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                OPButton(
                  label: l.siteCookieMore,
                  variant: OPButtonVariant.ghost,
                  compact: true,
                  onPressed: onMore,
                ),
                const SizedBox(width: OPSpace.sm),
                OPButton(label: l.siteCookieOk, compact: true, onPressed: onOk),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Maintenance extends StatelessWidget {
  const _Maintenance({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(OPSpace.xl),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const OPLogo(size: 36),
                const SizedBox(height: OPSpace.xl),
                Text(
                  l.siteMaintenanceTitle,
                  style: context.text.headlineMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: OPSpace.md),
                Text(
                  message.isEmpty ? l.siteMaintenanceBody : message,
                  style: context.text.bodyLarge,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
