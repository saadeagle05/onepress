import 'package:flutter/widgets.dart';

import 'currency.dart';

/// OnePress design tokens.
///
/// Every colour used in the app comes from here. Nothing else should hard-code
/// a hex value; widgets read colours through the theme (`context.op`) so that
/// light and dark mode stay in sync.
abstract final class OPColors {
  // Brand
  static const coral = Color(0xFFD63A24);
  static const coralHover = Color(0xFFB02E1B);
  static const charcoal = Color(0xFF1E1E1E);

  // Light surfaces
  static const background = Color(0xFFFAF8F6);
  static const card = Color(0xFFFFFFFF);
  static const tint = Color(0xFFFFE9E4);

  // Lines and secondary ink
  static const border = Color(0xFFEAE4DE);
  static const inputBorder = Color(0xFFDDD5CE);
  static const muted = Color(0xFF6B665C);
  static const star = Color(0xFFB9800F);

  // Dark mode
  static const darkBackground = Color(0xFF161816);
  static const darkCard = Color(0xFF222523);
  static const darkText = Color(0xFFF2EEE4);
  static const darkMuted = Color(0xFFA8A59C);
  static const darkPrimary = Color(0xFFFF8A75);

  // Body skin tones for the 2D model.
  static const skinLight = Color(0xFFF3D7C2);
  static const skinLightMedium = Color(0xFFE2B596);
  static const skinMedium = Color(0xFFC68E69);
  static const skinMediumDeep = Color(0xFF93603F);
  static const skinDeep = Color(0xFF5E3B26);
}

/// 4pt spacing scale.
abstract final class OPSpace {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 48;
  static const double huge = 64;

  /// Horizontal page padding.
  static const double gutterMobile = 20;
  static const double gutterTablet = 28;
  static const double gutterDesktop = 40;
}

abstract final class OPRadius {
  /// Checkboxes, tiny badges.
  static const double xs = 6;

  /// Tooltips, small tags, thumbnails inside a card.
  static const double small = 8;

  /// Swatches, mini cards and timer tiles.
  static const double medium = 12;

  static const double card = 16;
  static const double panel = 24;
  static const double panelLarge = 28;
  static const double input = 14;
  static const double pill = 999;

  static const xsAll = BorderRadius.all(Radius.circular(xs));
  static const smallAll = BorderRadius.all(Radius.circular(small));
  static const mediumAll = BorderRadius.all(Radius.circular(medium));
  static const cardAll = BorderRadius.all(Radius.circular(card));
  static const panelAll = BorderRadius.all(Radius.circular(panel));
  static const panelLargeAll = BorderRadius.all(Radius.circular(panelLarge));
  static const inputAll = BorderRadius.all(Radius.circular(input));
  static const pillAll = BorderRadius.all(Radius.circular(pill));
}

abstract final class OPSize {
  /// Minimum tap target for every button.
  static const double buttonMin = 44;

  /// Height of primary call-to-action buttons.
  static const double buttonMain = 52;

  static const double icon = 22;
  static const double iconSmall = 18;

  /// Gap between the edge of an [icon]-sized icon button and its glyph. The
  /// button lays out at the 48px Material tap target, so the glyph sits
  /// (48 - 22) / 2 = 13px in. Subtract this from the gutter to line the glyph
  /// up with the content edge.
  static const double iconButtonInset = (48 - icon) / 2;

  /// Mobile bottom navigation height (excluding safe area).
  static const double bottomNav = 68;
}

/// Font sizes used outside the theme's text styles. Screens should start
/// from a `context.text` style and only override the size with one of these.
abstract final class OPFontSize {
  /// Tiny labels: bottom navigation, badges, store tags on cards.
  static const double micro = 11;

  /// Small print: tooltips, meta lines, savings notes.
  static const double caption = 12;

  /// Compact body and links: header links, footer links.
  static const double compact = 14;

  /// Serif titles on cards and panels.
  static const double cardTitle = 24;

  /// Serif titles in larger panels (same as headlineSmall).
  static const double panelTitle = 26;

  /// Big serif numbers and the tablet page title.
  static const double display = 44;
}

/// How dense product grids are. Fewer, larger cards read as more premium.
abstract final class OPGrid {
  /// No grid ever shows more than this many products per row.
  static const int maxColumns = 4;

  /// A column is only added while every card can be at least this wide.
  static const double minTileWidth = 260;

  /// Smaller minimum on phones so two cards still fit side by side.
  static const double minTileWidthMobile = 150;

  /// Columns for a grid [width] pixels wide (2 to [maxColumns]).
  static int columnsFor(double width, {double minTile = minTileWidth}) =>
      (width / minTile).floor().clamp(2, maxColumns);
}

abstract final class OPBreakpoints {
  /// Below this width the app uses its dedicated mobile layouts.
  static const double mobile = 600;

  /// Below this width (and above [mobile]) layouts are tablet-sized.
  static const double desktop = 1024;

  /// Maximum width of page content.
  static const double maxContent = 1280;
}

/// Soft shadows only. Values are tuned for the warm off-white background.
abstract final class OPShadows {
  static const List<BoxShadow> soft = [
    BoxShadow(color: Color(0x0A1E1E1E), blurRadius: 3, offset: Offset(0, 1)),
    BoxShadow(color: Color(0x0D1E1E1E), blurRadius: 24, offset: Offset(0, 8)),
  ];

  static const List<BoxShadow> raised = [
    BoxShadow(color: Color(0x0F1E1E1E), blurRadius: 6, offset: Offset(0, 2)),
    BoxShadow(color: Color(0x1A1E1E1E), blurRadius: 36, offset: Offset(0, 16)),
  ];

  static const List<BoxShadow> floating = [
    BoxShadow(color: Color(0x141E1E1E), blurRadius: 10, offset: Offset(0, 4)),
    BoxShadow(color: Color(0x241E1E1E), blurRadius: 48, offset: Offset(0, 20)),
  ];

  /// Interpolates between [soft] (t = 0) and [raised] (t = 1).
  static List<BoxShadow> lift(double t) =>
      BoxShadow.lerpList(soft, raised, t.clamp(0.0, 1.0)) ?? soft;
}

/// Screen-size helpers.
extension OPResponsive on BuildContext {
  double get screenWidth => MediaQuery.sizeOf(this).width;

  bool get isMobile => screenWidth < OPBreakpoints.mobile;
  bool get isTablet =>
      screenWidth >= OPBreakpoints.mobile &&
      screenWidth < OPBreakpoints.desktop;
  bool get isDesktop => screenWidth >= OPBreakpoints.desktop;

  /// Horizontal page padding for the current screen size.
  double get gutter {
    if (isMobile) return OPSpace.gutterMobile;
    if (isTablet) return OPSpace.gutterTablet;
    return OPSpace.gutterDesktop;
  }
}

/// Text formatting shared across the app.
abstract final class OPFormat {
  static final RegExp _thousands = RegExp(r'\B(?=(\d{3})+(?!\d))');

  /// Symbol shown before every price. Comes from [AppCurrency], the one
  /// place that sets the shop's currency.
  static const currencySymbol = AppCurrency.symbol;

  /// Formats a price in Turkish lira, the Turkish way.
  ///
  /// Whole amounts are shown without decimals (`₺129`); anything else gets
  /// two decimals (`₺1.249,50`). Pass [decimals] to force a precision.
  static String price(num value, {int? decimals}) {
    final negative = value < 0;
    final abs = value.abs();
    final digits = decimals ?? (abs == abs.roundToDouble() ? 0 : 2);
    final fixed = abs.toStringAsFixed(digits);
    final parts = fixed.split('.');
    final whole = parts.first.replaceAllMapped(
      _thousands,
      (_) => AppCurrency.thousandsSeparator,
    );
    final fraction = parts.length > 1
        ? '${AppCurrency.decimalSeparator}${parts[1]}'
        : '';
    // Wrapped in an invisible left-to-right isolate (U+2066 ... U+2069) so
    // the sign stays before the number inside Arabic, Dari and Pashto
    // sentences: next to Arabic letters, digits otherwise turn "Arabic" and
    // the ₺ jumps to the other side ("7.574,97₺"). No effect in English.
    return '$_ltrIsolate${negative ? '-' : ''}'
        '$currencySymbol$whole$fraction$_popIsolate';
  }

  static const _ltrIsolate = '\u2066';
  static const _popIsolate = '\u2069';

  /// [price] without the direction marks, for plain-text uses that don't
  /// need them.
  static String plainPrice(num value, {int? decimals}) => price(
    value,
    decimals: decimals,
  ).replaceAll(_ltrIsolate, '').replaceAll(_popIsolate, '');

  /// `1 piece`, `3 pieces`.
  static String plural(int count, String singular, [String? plural]) =>
      '$count ${count == 1 ? singular : (plural ?? '${singular}s')}';
}
