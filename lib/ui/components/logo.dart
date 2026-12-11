import 'package:flutter/material.dart';

/// The OnePress logo: a gold eagle carrying a shopping bag, above the word
/// "Onepress". Original artwork: docs/brand/onepress-logo-original.jpeg.
///
/// Two versions are drawn from it with transparent backgrounds: white "One"
/// and bag for dark panels, charcoal "One" and bag for light pages.
class OPLogo extends StatelessWidget {
  const OPLogo({
    super.key,
    this.size = 26,
    this.onDark = false,
    this.dotScale = 1,
  });

  /// Scale of the logo; its height is about twice this.
  final double size;

  /// Use the version for charcoal panels.
  final bool onDark;

  /// Scales the logo, for a "press" animation.
  final double dotScale;

  /// Logo height for a given [size].
  static double heightFor(double size) => size * 2.1;

  @override
  Widget build(BuildContext context) {
    final dark = onDark || Theme.of(context).brightness == Brightness.dark;
    final height = heightFor(size);

    return Semantics(
      label: 'OnePress',
      image: true,
      excludeSemantics: true,
      child: Transform.scale(
        scale: dotScale,
        child: Image.asset(
          dark
              ? 'assets/images/logo/logo-on-dark.webp'
              : 'assets/images/logo/logo-on-light.webp',
          height: height,
          // Same proportions as the artwork, so layout never jumps.
          width: height * 1242 / 672,
          filterQuality: FilterQuality.medium,
          excludeFromSemantics: true,
        ),
      ),
    );
  }
}
