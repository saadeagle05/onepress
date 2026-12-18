import 'package:flutter/widgets.dart';

/// Lets a language Flutter's own widgets don't speak (Somali) use another
/// language's texts for them instead of failing. Flutter's built-in labels
/// (tooltips like "Back", date pickers) then show in [fallback]; the app's
/// own texts still come from AppLocalizations.
///
/// Put each one after the delegate it wraps: Localizations uses the first
/// delegate of a type that supports the locale, so this only steps in when
/// [inner] can't.
class FallbackLocalizationsDelegate<T> extends LocalizationsDelegate<T> {
  const FallbackLocalizationsDelegate(
    this.inner, {
    this.fallback = const Locale('en'),
  });

  final LocalizationsDelegate<T> inner;
  final Locale fallback;

  @override
  bool isSupported(Locale locale) => !inner.isSupported(locale);

  @override
  Future<T> load(Locale locale) => inner.load(fallback);

  @override
  bool shouldReload(FallbackLocalizationsDelegate<T> old) => false;

  @override
  Type get type => T;
}
