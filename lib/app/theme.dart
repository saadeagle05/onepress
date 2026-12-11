import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/local_store.dart';
import 'tokens.dart';

/// OnePress-specific colours that Material's [ColorScheme] has no slot for.
///
/// Read it with `context.op`. It lerps, so the dark-mode switch animates
/// every surface smoothly.
@immutable
class OPPalette extends ThemeExtension<OPPalette> {
  const OPPalette({
    required this.background,
    required this.card,
    required this.ink,
    required this.muted,
    required this.primary,
    required this.primaryHover,
    required this.onPrimary,
    required this.tint,
    required this.border,
    required this.inputBorder,
    required this.star,
    required this.charcoal,
    required this.onCharcoal,
    required this.onCharcoalMuted,
  });

  final Color background;
  final Color card;
  final Color ink;
  final Color muted;
  final Color primary;
  final Color primaryHover;
  final Color onPrimary;

  /// Soft coral tint used behind product art and for subtle highlights.
  final Color tint;
  final Color border;
  final Color inputBorder;
  final Color star;

  /// Dark brand surface: hero, login panel, footer, badges and toasts.
  final Color charcoal;
  final Color onCharcoal;
  final Color onCharcoalMuted;

  static const light = OPPalette(
    background: OPColors.background,
    card: OPColors.card,
    ink: OPColors.charcoal,
    muted: OPColors.muted,
    primary: OPColors.coral,
    primaryHover: OPColors.coralHover,
    onPrimary: OPColors.card,
    tint: OPColors.tint,
    border: OPColors.border,
    inputBorder: OPColors.inputBorder,
    star: OPColors.star,
    charcoal: OPColors.charcoal,
    onCharcoal: OPColors.background,
    onCharcoalMuted: Color(0xFFB4AEA6),
  );

  // Dark mode lines and tints are derived from the dark palette so that no new
  // hues are introduced.
  static final dark = OPPalette(
    background: OPColors.darkBackground,
    card: OPColors.darkCard,
    ink: OPColors.darkText,
    muted: OPColors.darkMuted,
    primary: OPColors.darkPrimary,
    primaryHover: Color.lerp(OPColors.darkPrimary, OPColors.darkText, 0.22)!,
    onPrimary: OPColors.charcoal,
    tint: Color.alphaBlend(
      OPColors.darkPrimary.withValues(alpha: 0.13),
      OPColors.darkCard,
    ),
    border: Color.alphaBlend(
      OPColors.darkText.withValues(alpha: 0.09),
      OPColors.darkCard,
    ),
    inputBorder: Color.alphaBlend(
      OPColors.darkText.withValues(alpha: 0.17),
      OPColors.darkCard,
    ),
    star: OPColors.star,
    charcoal: Color.alphaBlend(
      OPColors.darkText.withValues(alpha: 0.05),
      OPColors.darkCard,
    ),
    onCharcoal: OPColors.darkText,
    onCharcoalMuted: OPColors.darkMuted,
  );

  @override
  OPPalette copyWith({
    Color? background,
    Color? card,
    Color? ink,
    Color? muted,
    Color? primary,
    Color? primaryHover,
    Color? onPrimary,
    Color? tint,
    Color? border,
    Color? inputBorder,
    Color? star,
    Color? charcoal,
    Color? onCharcoal,
    Color? onCharcoalMuted,
  }) {
    return OPPalette(
      background: background ?? this.background,
      card: card ?? this.card,
      ink: ink ?? this.ink,
      muted: muted ?? this.muted,
      primary: primary ?? this.primary,
      primaryHover: primaryHover ?? this.primaryHover,
      onPrimary: onPrimary ?? this.onPrimary,
      tint: tint ?? this.tint,
      border: border ?? this.border,
      inputBorder: inputBorder ?? this.inputBorder,
      star: star ?? this.star,
      charcoal: charcoal ?? this.charcoal,
      onCharcoal: onCharcoal ?? this.onCharcoal,
      onCharcoalMuted: onCharcoalMuted ?? this.onCharcoalMuted,
    );
  }

  @override
  OPPalette lerp(ThemeExtension<OPPalette>? other, double t) {
    if (other is! OPPalette) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return OPPalette(
      background: l(background, other.background),
      card: l(card, other.card),
      ink: l(ink, other.ink),
      muted: l(muted, other.muted),
      primary: l(primary, other.primary),
      primaryHover: l(primaryHover, other.primaryHover),
      onPrimary: l(onPrimary, other.onPrimary),
      tint: l(tint, other.tint),
      border: l(border, other.border),
      inputBorder: l(inputBorder, other.inputBorder),
      star: l(star, other.star),
      charcoal: l(charcoal, other.charcoal),
      onCharcoal: l(onCharcoal, other.onCharcoal),
      onCharcoalMuted: l(onCharcoalMuted, other.onCharcoalMuted),
    );
  }
}

extension OPThemeContext on BuildContext {
  /// The OnePress palette for the current theme.
  OPPalette get op => Theme.of(this).extension<OPPalette>() ?? OPPalette.light;

  TextTheme get text => Theme.of(this).textTheme;

  /// Page title: 56px on desktop, 34px on mobile.
  TextStyle get pageTitleStyle {
    final t = Theme.of(this).textTheme;
    if (isMobile) return t.displaySmall!;
    if (isTablet) {
      return t.displayMedium!.copyWith(fontSize: OPFontSize.display);
    }
    return t.displayLarge!;
  }

  /// Section title: 34px on desktop, 26px on mobile.
  TextStyle get sectionTitleStyle {
    final t = Theme.of(this).textTheme;
    return isMobile ? t.headlineSmall! : t.headlineLarge!;
  }
}

/// The two app themes. They are built once and cached.
abstract final class OPTheme {
  /// Kept so existing widget tests that set it still compile. Fraunces and
  /// Inter are now bundled assets (see pubspec.yaml), so the app never fetches
  /// fonts at runtime and this flag no longer changes anything.
  static bool useGoogleFonts = false;

  /// Arabic and Dari letters come from Noto Sans Arabic: Fraunces and Inter
  /// have none.
  static const _arabicFallback = ['NotoSansArabic'];

  static TextStyle _serif(Color color) => TextStyle(
    fontFamily: 'Fraunces',
    fontFamilyFallback: _arabicFallback,
    fontWeight: FontWeight.w400,
    color: color,
  );

  static TextStyle _sans(Color color) => TextStyle(
    fontFamily: 'Inter',
    fontFamilyFallback: _arabicFallback,
    color: color,
  );

  static final ThemeData light = _build(Brightness.light, OPPalette.light);
  static final ThemeData dark = _build(Brightness.dark, OPPalette.dark);

  static TextTheme _textTheme(OPPalette p) {
    final serif = _serif(p.ink);
    final sans = _sans(p.ink);

    return TextTheme(
      // Page titles
      displayLarge: serif.copyWith(
        fontSize: 56,
        height: 1.04,
        letterSpacing: -1.4,
      ),
      displayMedium: serif.copyWith(
        fontSize: 52,
        height: 1.05,
        letterSpacing: -1.2,
      ),
      displaySmall: serif.copyWith(
        fontSize: 34,
        height: 1.1,
        letterSpacing: -0.6,
      ),
      // Section titles
      headlineLarge: serif.copyWith(
        fontSize: 34,
        height: 1.12,
        letterSpacing: -0.6,
      ),
      headlineMedium: serif.copyWith(
        fontSize: 30,
        height: 1.15,
        letterSpacing: -0.4,
      ),
      headlineSmall: serif.copyWith(
        fontSize: 26,
        height: 1.18,
        letterSpacing: -0.3,
      ),
      // UI titles
      titleLarge: sans.copyWith(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        height: 1.3,
        letterSpacing: -0.2,
      ),
      titleMedium: sans.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        height: 1.35,
        letterSpacing: -0.1,
      ),
      titleSmall: sans.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        height: 1.35,
      ),
      // Body
      bodyLarge: sans.copyWith(
        fontSize: 15,
        fontWeight: FontWeight.w400,
        height: 1.55,
      ),
      bodyMedium: sans.copyWith(
        fontSize: 15,
        fontWeight: FontWeight.w400,
        height: 1.5,
      ),
      bodySmall: sans.copyWith(
        fontSize: 13,
        fontWeight: FontWeight.w400,
        height: 1.45,
        color: p.muted,
      ),
      // Buttons and labels. labelSmall is the 12px uppercase label; call
      // `.toUpperCase()` on the string when using it.
      labelLarge: sans.copyWith(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        height: 1.2,
        letterSpacing: 0,
      ),
      labelMedium: sans.copyWith(
        fontSize: 13,
        fontWeight: FontWeight.w500,
        height: 1.25,
      ),
      labelSmall: sans.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        height: 1.2,
        letterSpacing: 1.4,
        color: p.muted,
      ),
    );
  }

  static ThemeData _build(Brightness brightness, OPPalette p) {
    final text = _textTheme(p);
    final buttonText = text.labelLarge!;

    final scheme = ColorScheme(
      brightness: brightness,
      primary: p.primary,
      onPrimary: p.onPrimary,
      primaryContainer: p.tint,
      onPrimaryContainer: p.ink,
      secondary: p.charcoal,
      onSecondary: p.onCharcoal,
      secondaryContainer: p.tint,
      onSecondaryContainer: p.ink,
      tertiary: p.star,
      onTertiary: p.card,
      error: p.primary,
      onError: p.onPrimary,
      errorContainer: p.tint,
      onErrorContainer: p.ink,
      surface: p.card,
      onSurface: p.ink,
      onSurfaceVariant: p.muted,
      surfaceDim: p.background,
      surfaceBright: p.card,
      surfaceContainerLowest: p.card,
      surfaceContainerLow: p.card,
      surfaceContainer: p.card,
      surfaceContainerHigh: p.card,
      surfaceContainerHighest: p.background,
      outline: p.inputBorder,
      outlineVariant: p.border,
      shadow: OPColors.charcoal,
      scrim: OPColors.charcoal,
      inverseSurface: p.charcoal,
      onInverseSurface: p.onCharcoal,
      inversePrimary: p.primary,
      surfaceTint: Colors.transparent,
    );

    OutlineInputBorder inputBorder(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: OPRadius.inputAll,
          borderSide: BorderSide(color: color, width: width),
        );

    final focusRing = p.primary.withValues(alpha: 0.14);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      extensions: [p],
      scaffoldBackgroundColor: p.background,
      canvasColor: p.background,
      cardColor: p.card,
      dividerColor: p.border,
      textTheme: text,
      primaryTextTheme: text,
      fontFamily: _sans(p.ink).fontFamily,
      fontFamilyFallback: _arabicFallback,
      splashFactory: InkRipple.splashFactory,
      hoverColor: p.ink.withValues(alpha: 0.04),
      focusColor: focusRing,
      highlightColor: Colors.transparent,
      splashColor: p.ink.withValues(alpha: 0.06),
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      iconTheme: IconThemeData(color: p.ink, size: OPSize.icon),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: p.primary,
        selectionColor: p.primary.withValues(alpha: 0.22),
        selectionHandleColor: p.primary,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: p.background,
        foregroundColor: p.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        titleTextStyle: text.headlineSmall!.copyWith(
          fontSize: OPFontSize.cardTitle,
        ),
        iconTheme: IconThemeData(color: p.ink, size: OPSize.icon),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(
            Size(64, OPSize.buttonMain),
          ),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: 28),
          ),
          shape: const WidgetStatePropertyAll(StadiumBorder()),
          elevation: const WidgetStatePropertyAll(0),
          textStyle: WidgetStatePropertyAll(buttonText),
          animationDuration: const Duration(milliseconds: 150),
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) return p.border;
            if (states.contains(WidgetState.pressed) ||
                states.contains(WidgetState.hovered)) {
              return p.primaryHover;
            }
            return p.primary;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) return p.muted;
            return p.onPrimary;
          }),
          overlayColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.pressed)) {
              return p.onPrimary.withValues(alpha: 0.10);
            }
            if (states.contains(WidgetState.focused)) {
              return p.onPrimary.withValues(alpha: 0.14);
            }
            return Colors.transparent;
          }),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(
            Size(64, OPSize.buttonMain),
          ),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: 26),
          ),
          shape: const WidgetStatePropertyAll(StadiumBorder()),
          textStyle: WidgetStatePropertyAll(buttonText),
          animationDuration: const Duration(milliseconds: 150),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) return p.muted;
            return p.ink;
          }),
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.hovered) ||
                states.contains(WidgetState.pressed)) {
              return p.tint;
            }
            return Colors.transparent;
          }),
          side: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.focused)) {
              return BorderSide(color: p.primary, width: 1.5);
            }
            if (states.contains(WidgetState.hovered)) {
              return BorderSide(color: p.ink.withValues(alpha: 0.35));
            }
            return BorderSide(color: p.inputBorder);
          }),
          overlayColor: const WidgetStatePropertyAll(Colors.transparent),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(Size(44, OPSize.buttonMin)),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: 16),
          ),
          shape: const WidgetStatePropertyAll(StadiumBorder()),
          textStyle: WidgetStatePropertyAll(buttonText),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) return p.muted;
            if (states.contains(WidgetState.hovered)) return p.primaryHover;
            return p.primary;
          }),
          overlayColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.focused)) return focusRing;
            if (states.contains(WidgetState.pressed)) return p.tint;
            return Colors.transparent;
          }),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(
            Size(OPSize.buttonMin, OPSize.buttonMin),
          ),
          iconSize: const WidgetStatePropertyAll(OPSize.icon),
          foregroundColor: WidgetStatePropertyAll(p.ink),
          shape: const WidgetStatePropertyAll(CircleBorder()),
          overlayColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.focused)) return focusRing;
            if (states.contains(WidgetState.pressed)) return p.border;
            if (states.contains(WidgetState.hovered)) {
              return p.ink.withValues(alpha: 0.05);
            }
            return Colors.transparent;
          }),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: p.card,
        isDense: false,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 16,
        ),
        hintStyle: text.bodyMedium!.copyWith(color: p.muted),
        labelStyle: text.bodyMedium!.copyWith(color: p.muted),
        floatingLabelStyle: text.bodyMedium!.copyWith(color: p.ink),
        helperStyle: text.bodySmall,
        errorStyle: text.bodySmall!.copyWith(color: p.primary),
        prefixIconColor: p.muted,
        suffixIconColor: p.muted,
        border: inputBorder(p.inputBorder),
        enabledBorder: inputBorder(p.inputBorder),
        focusedBorder: inputBorder(p.primary, 1.5),
        errorBorder: inputBorder(p.primary),
        focusedErrorBorder: inputBorder(p.primary, 1.5),
        disabledBorder: inputBorder(p.border),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: p.card,
        selectedColor: p.primary,
        disabledColor: p.border,
        checkmarkColor: p.onPrimary,
        showCheckmark: false,
        labelStyle: text.labelMedium!.copyWith(color: p.ink),
        secondaryLabelStyle: text.labelMedium!.copyWith(color: p.onPrimary),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        labelPadding: const EdgeInsets.symmetric(horizontal: 4),
        shape: StadiumBorder(side: BorderSide(color: p.border)),
        side: BorderSide(color: p.border),
        elevation: 0,
        pressElevation: 0,
        iconTheme: IconThemeData(color: p.ink, size: OPSize.iconSmall),
      ),
      cardTheme: CardThemeData(
        color: p.card,
        elevation: 0,
        margin: EdgeInsets.zero,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: OPRadius.cardAll,
          side: BorderSide(color: p.border),
        ),
      ),
      dividerTheme: DividerThemeData(color: p.border, thickness: 1, space: 1),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return p.onPrimary;
          return p.card;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return p.primary;
          return p.inputBorder;
        }),
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
        thumbIcon: const WidgetStatePropertyAll(null),
        overlayColor: WidgetStatePropertyAll(focusRing),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return p.primary;
          return Colors.transparent;
        }),
        checkColor: WidgetStatePropertyAll(p.onPrimary),
        side: BorderSide(color: p.inputBorder, width: 1.5),
        shape: const RoundedRectangleBorder(borderRadius: OPRadius.xsAll),
        overlayColor: WidgetStatePropertyAll(focusRing),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return p.primary;
          return p.inputBorder;
        }),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: p.primary,
        inactiveTrackColor: p.border,
        thumbColor: p.primary,
        overlayColor: focusRing,
        trackHeight: 3,
        valueIndicatorColor: p.charcoal,
        valueIndicatorTextStyle: text.labelMedium!.copyWith(
          color: p.onCharcoal,
        ),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: p.ink,
        unselectedLabelColor: p.muted,
        labelStyle: buttonText,
        unselectedLabelStyle: buttonText.copyWith(fontWeight: FontWeight.w500),
        indicatorSize: TabBarIndicatorSize.label,
        indicator: UnderlineTabIndicator(
          borderSide: BorderSide(color: p.primary, width: 2),
          borderRadius: OPRadius.pillAll,
        ),
        dividerColor: p.border,
        overlayColor: const WidgetStatePropertyAll(Colors.transparent),
        splashFactory: NoSplash.splashFactory,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: p.card,
        modalBackgroundColor: p.card,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        modalElevation: 0,
        showDragHandle: true,
        dragHandleColor: p.inputBorder,
        dragHandleSize: const Size(40, 4),
        modalBarrierColor: OPColors.charcoal.withValues(alpha: 0.4),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(OPRadius.panelLarge),
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: p.card,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        barrierColor: OPColors.charcoal.withValues(alpha: 0.45),
        shape: const RoundedRectangleBorder(borderRadius: OPRadius.panelAll),
        titleTextStyle: text.headlineSmall,
        contentTextStyle: text.bodyMedium,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: p.charcoal,
        contentTextStyle: text.bodyMedium!.copyWith(
          color: p.onCharcoal,
          fontWeight: FontWeight.w500,
        ),
        actionTextColor: p.primary == OPColors.coral
            ? OPColors.tint
            : p.primary,
        behavior: SnackBarBehavior.floating,
        elevation: 0,
        insetPadding: const EdgeInsets.all(OPSpace.lg),
        shape: const RoundedRectangleBorder(borderRadius: OPRadius.inputAll),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: p.charcoal,
          borderRadius: OPRadius.smallAll,
        ),
        textStyle: text.labelMedium!.copyWith(
          color: p.onCharcoal,
          fontSize: OPFontSize.caption,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        waitDuration: const Duration(milliseconds: 400),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: p.primary,
        linearTrackColor: p.border,
        circularTrackColor: Colors.transparent,
      ),
      listTileTheme: ListTileThemeData(
        iconColor: p.ink,
        textColor: p.ink,
        titleTextStyle: text.bodyMedium!.copyWith(fontWeight: FontWeight.w500),
        subtitleTextStyle: text.bodySmall,
        minVerticalPadding: 14,
        contentPadding: const EdgeInsets.symmetric(horizontal: OPSpace.lg),
        shape: const RoundedRectangleBorder(borderRadius: OPRadius.cardAll),
      ),
      scrollbarTheme: ScrollbarThemeData(
        thumbColor: WidgetStatePropertyAll(p.inputBorder),
        radius: Radius.circular(OPRadius.small),
        thickness: const WidgetStatePropertyAll(6),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: p.card,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        textStyle: text.bodyMedium,
        shape: RoundedRectangleBorder(
          borderRadius: OPRadius.cardAll,
          side: BorderSide(color: p.border),
        ),
      ),
      badgeTheme: BadgeThemeData(
        backgroundColor: p.primary,
        textColor: p.onPrimary,
        textStyle: text.labelMedium!.copyWith(
          fontSize: OPFontSize.micro,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// Light / dark switch. Riverpod so the Account screen can toggle it and the
/// whole app re-themes with an animated transition.
class ThemeModeController extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    final store = ref.watch(localStoreProvider);
    listenSelf((_, mode) => store.write(StoreKeys.theme, mode.name));
    return enumByName(ThemeMode.values, store.read(StoreKeys.theme)) ??
        ThemeMode.light;
  }

  void setMode(ThemeMode mode) => state = mode;

  void setDark(bool dark) => state = dark ? ThemeMode.dark : ThemeMode.light;

  void toggle() => setDark(state != ThemeMode.dark);
}

final themeModeProvider = NotifierProvider<ThemeModeController, ThemeMode>(
  ThemeModeController.new,
);

/// Lets mouse and trackpad drag horizontal rows on the web, like touch does.
class OPScrollBehavior extends MaterialScrollBehavior {
  const OPScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => const {
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
    PointerDeviceKind.trackpad,
    PointerDeviceKind.stylus,
  };
}
