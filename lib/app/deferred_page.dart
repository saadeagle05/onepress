import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../ui/components/components.dart';
import 'tokens.dart';

/// A page whose code is downloaded the first time it is opened, so the first
/// download (main.dart.js) stays small and Home shows sooner.
///
/// Use with a `deferred as` import: `DeferredPage(name: 'outfit',
/// load: outfit.loadLibrary, builder: (_) => outfit.OutfitBuilderScreen())`.
/// [name] identifies the library. Once it has loaded, later visits build at
/// once. Outside the web, loading is instant.
class DeferredPage extends StatefulWidget {
  const DeferredPage({
    super.key,
    required this.name,
    required this.load,
    required this.builder,
  });

  final String name;
  final Future<void> Function() load;
  final WidgetBuilder builder;

  static final _loads = <String, Future<void>>{};
  static final _loaded = <String>{};

  /// Starts downloading library [name] without opening its page. Safe to
  /// call more than once.
  static Future<void> prefetch(String name, Future<void> Function() load) =>
      _loads[name] ??= load().then((_) => _loaded.add(name)).catchError((
        Object e,
      ) {
        // A failed download is retried the next time the page opens.
        _loads.remove(name);
        throw e;
      });

  static bool _allLoaded = false;

  /// Called once every deferred library has loaded (see loadAllPages).
  static void markAllLoaded() => _allLoaded = true;

  @override
  State<DeferredPage> createState() => _DeferredPageState();
}

class _DeferredPageState extends State<DeferredPage> {
  late Future<void> _future = DeferredPage.prefetch(widget.name, widget.load);

  @override
  Widget build(BuildContext context) {
    if (DeferredPage._allLoaded || DeferredPage._loaded.contains(widget.name)) {
      return widget.builder(context);
    }
    return FutureBuilder<void>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.done &&
            !snapshot.hasError) {
          return widget.builder(context);
        }
        final l = context.l10n;
        return Scaffold(
          body: Center(
            child: snapshot.hasError
                ? Padding(
                    padding: EdgeInsets.all(context.gutter),
                    child: EmptyState(
                      icon: OPIcons.info,
                      title: l.deferredLoadErrorTitle,
                      message: l.deferredLoadErrorMessage,
                      actionLabel: l.commonTryAgain,
                      onAction: () => setState(
                        () => _future = DeferredPage.prefetch(
                          widget.name,
                          widget.load,
                        ),
                      ),
                    ),
                  )
                : const SizedBox.square(
                    dimension: 28,
                    child: CircularProgressIndicator(strokeWidth: 2.5),
                  ),
          ),
        );
      },
    );
  }
}

/// Downloads the pages shoppers open most, once the first page is showing,
/// so opening them later is instant.
void prefetchLikelyPages(Map<String, Future<void> Function()> loads) {
  // Only the web downloads code in parts; elsewhere everything is loaded.
  if (!kIsWeb) return;
  WidgetsBinding.instance.addPostFrameCallback((_) {
    Timer(const Duration(seconds: 2), () {
      loads.forEach((name, load) {
        unawaited(DeferredPage.prefetch(name, load).catchError((_) {}));
      });
    });
  });
}
