import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/market.dart';
import 'local_store.dart';
import 'models/store.dart';

/// The languages the app is translated into (lib/l10n/app_*.arb).
enum AppLanguage {
  english('English', 'English', 'en'),
  turkish('Turkish', 'Türkçe', 'tr'),
  arabic('Arabic', 'العربية', 'ar'),
  french('French', 'Français', 'fr'),
  somali('Somali', 'Soomaali', 'so');

  const AppLanguage(this.label, this.nativeName, this.code);
  final String label;

  /// The language's name in itself, as shown in the picker.
  final String nativeName;
  final String code;

  Locale get locale => Locale(code);

  /// Arabic reads right to left.
  bool get isRtl => code == 'ar';
}

/// Style tags the shopper can pick on their profile.
const styleOptions = [
  'Minimal',
  'Classic',
  'Smart casual',
  'Streetwear',
  'Modest',
  'Athleisure',
  'Boho',
];

const clothingSizes = ['XS', 'S', 'M', 'L', 'XL'];
const shoeSizes = ['38', '39', '40', '41', '42', '43', '44'];

/// The shopper's settings. In memory for now; swap for Firestore later.
class ShopperPreferences {
  const ShopperPreferences({
    this.styles = const {'Minimal', 'Smart casual'},
    this.stores = const {...Store.shown},
    this.language = AppLanguage.english,
    // Off until the shopper asks: alerts need an account or an email.
    this.priceAlerts = false,
    this.clothingSize = 'M',
    this.shoeSize = '41',
    this.displayName,
    this.email,
    this.country,
  });

  final Set<String> styles;
  final Set<Store> stores;
  final AppLanguage language;
  final bool priceAlerts;
  final String clothingSize;
  final String shoeSize;

  /// Edits made in "Personal details"; override the signed-in user's values.
  final String? displayName;
  final String? email;

  /// Where the shopper lives (East Africa shop); null until they pick.
  final ShopCountry? country;

  ShopperPreferences copyWith({
    Set<String>? styles,
    Set<Store>? stores,
    AppLanguage? language,
    bool? priceAlerts,
    String? clothingSize,
    String? shoeSize,
    String? displayName,
    String? email,
    ShopCountry? country,
  }) {
    return ShopperPreferences(
      styles: styles ?? this.styles,
      stores: stores ?? this.stores,
      language: language ?? this.language,
      priceAlerts: priceAlerts ?? this.priceAlerts,
      clothingSize: clothingSize ?? this.clothingSize,
      shoeSize: shoeSize ?? this.shoeSize,
      displayName: displayName ?? this.displayName,
      email: email ?? this.email,
      country: country ?? this.country,
    );
  }

  Map<String, Object?> toJson() => {
    'styles': styles.toList(),
    'stores': [for (final s in stores) s.name],
    'language': language.name,
    'priceAlerts': priceAlerts,
    'clothingSize': clothingSize,
    'shoeSize': shoeSize,
    'displayName': displayName,
    'email': email,
    'country': country?.name,
  };

  /// Rebuilds saved settings. Anything missing or unknown keeps its default.
  static ShopperPreferences fromJson(Object? json) {
    const d = ShopperPreferences();
    final m = jsonAs<Map<String, dynamic>>(json);
    if (m == null) return d;
    final styles = jsonAs<List<dynamic>>(m['styles'])
        ?.whereType<String>()
        .where(styleOptions.contains)
        .toSet();
    final stores = jsonAs<List<dynamic>>(m['stores'])
        ?.map((n) => enumByName(Store.shown, n))
        .whereType<Store>()
        .toSet();
    final clothing = jsonAs<String>(m['clothingSize']);
    final shoe = jsonAs<String>(m['shoeSize']);
    return ShopperPreferences(
      styles: styles ?? d.styles,
      stores: (stores == null || stores.isEmpty) ? d.stores : stores,
      language: enumByName(AppLanguage.values, m['language']) ?? d.language,
      priceAlerts: jsonAs<bool>(m['priceAlerts']) ?? d.priceAlerts,
      clothingSize: clothingSizes.contains(clothing)
          ? clothing!
          : d.clothingSize,
      shoeSize: shoeSizes.contains(shoe) ? shoe! : d.shoeSize,
      displayName: jsonAs<String>(m['displayName']),
      email: jsonAs<String>(m['email']),
      country: enumByName(ShopCountry.values, m['country']),
    );
  }
}

class PreferencesController extends Notifier<ShopperPreferences> {
  @override
  ShopperPreferences build() {
    final store = ref.watch(localStoreProvider);
    listenSelf(
      (_, prefs) => store.write(StoreKeys.preferences, prefs.toJson()),
    );
    return ShopperPreferences.fromJson(store.read(StoreKeys.preferences));
  }

  void toggleStyle(String style) {
    final styles = {...state.styles};
    if (!styles.remove(style)) styles.add(style);
    state = state.copyWith(styles: styles);
  }

  /// Turns a store on or off. At least one store always stays on; returns
  /// false if the change was refused for that reason.
  bool toggleStore(Store store) {
    final stores = {...state.stores};
    if (stores.contains(store)) {
      if (stores.length == 1) return false;
      stores.remove(store);
    } else {
      stores.add(store);
    }
    state = state.copyWith(stores: stores);
    return true;
  }

  void setLanguage(AppLanguage language) =>
      state = state.copyWith(language: language);

  void setCountry(ShopCountry country) =>
      state = state.copyWith(country: country);

  void setPriceAlerts(bool on) => state = state.copyWith(priceAlerts: on);

  void setSizes({String? clothing, String? shoe}) =>
      state = state.copyWith(clothingSize: clothing, shoeSize: shoe);

  /// Saves an email for price-drop alerts without asking for a name.
  void setEmail(String email) => state = state.copyWith(email: email.trim());

  void setDetails({required String name, required String email}) =>
      state = state.copyWith(displayName: name.trim(), email: email.trim());
}

final preferencesProvider =
    NotifierProvider<PreferencesController, ShopperPreferences>(
      PreferencesController.new,
    );
