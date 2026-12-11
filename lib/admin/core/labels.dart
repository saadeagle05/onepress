import '../../data/models/product.dart';
import '../../data/models/store.dart';
import '../../l10n/l10n.dart';

/// Display names for keys stored in the database.

String storeLabel(String key) => Store.fromKey(key)?.label ?? key;

String categoryLabel(AppLocalizations l, String key) =>
    switch (ProductCategory.values.where((c) => c.name == key).firstOrNull) {
      ProductCategory.women => l.catWomen,
      ProductCategory.men => l.catMen,
      ProductCategory.tech => l.catTech,
      ProductCategory.home => l.catHome,
      null => key == 'unknown' ? l.admUnknown : key,
    };

/// Countries are stored as two-letter codes ("TR"); unknown ones say so.
String countryLabel(AppLocalizations l, String code) =>
    code.isEmpty || code == 'unknown' ? l.admUnknown : code;

String deviceLabel(AppLocalizations l, String key) => switch (key) {
  'phone' => l.admDevicePhone,
  'tablet' => l.admDeviceTablet,
  'computer' => l.admDeviceComputer,
  _ => l.admUnknown,
};

String genderLabel(AppLocalizations l, String key) => switch (key) {
  'women' => l.catWomen,
  'men' => l.catMen,
  'unisex' => l.admUnisex,
  _ => key,
};
