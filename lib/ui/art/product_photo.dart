import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../data/models/product.dart';
import 'product_art.dart';

/// A product's photo from the backend ([Product.imageUrl], a web address),
/// cropped to fill its box. A product without one, or whose photo fails to
/// load, shows its own drawn picture ([ProductArt] from [Product.art]), so
/// the shopper always sees what the product looks like: never another
/// product's picture and never an empty box.
///
/// This is the ONE picture for a product: every screen (cards, product page,
/// Saved, Compare, Outfit Builder lists) shows a product through this widget,
/// so the same product never looks different on two pages.
class ProductPhoto extends StatelessWidget {
  const ProductPhoto({
    super.key,
    required this.product,
    this.radius = 12,
    this.semanticLabel,
    this.url,
    this.fit = BoxFit.cover,
    this.detail = 1,
  });

  final Product product;

  /// Another of the product's pictures to show instead of the main one
  /// (the product page's gallery).
  final String? url;

  /// How the picture fills its box: covering it (cards), or whole (zoomed).
  final BoxFit fit;

  /// How many times sharper than its box the picture is decoded: above 1
  /// where it gets magnified (the product page's zoom).
  final double detail;
  final double radius;

  /// Describes the picture for screen readers. Omit when the surrounding card
  /// already names the product.
  final String? semanticLabel;

  /// Whether [product] has a photo to show.
  static bool hasPhoto(Product product) => _webUrl(product) != null;

  /// [Product.imageUrl] when it is a web address (`https://...`).
  static String? _webUrl(Product product) {
    final url = product.imageUrl;
    if (url == null) return null;
    final uri = Uri.tryParse(url);
    return uri != null && (uri.scheme == 'https' || uri.scheme == 'http')
        ? url
        : null;
  }

  @override
  Widget build(BuildContext context) {
    final url = this.url ?? _webUrl(product);
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final picture = LayoutBuilder(
      builder: (context, constraints) {
        final placeholder = ProductArt(art: product.art, radius: radius);
        if (url == null) return placeholder;
        // Decode at the size it is shown, not the full upload resolution.
        final width = constraints.maxWidth.isFinite
            ? (constraints.maxWidth * dpr * detail).round()
            : null;
        return _frame(
          context,
          Image(
            image: ResizeImage.resizeIfNeeded(
              width,
              null,
              // Stores whose image servers don't allow other sites to read
              // their pictures (CORS) still show, as a plain web image.
              NetworkImage(
                url,
                webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
              ),
            ),
            fit: fit,
            gaplessPlayback: true,
            frameBuilder: (context, child, frame, sync) => sync
                ? child
                : AnimatedOpacity(
                    opacity: frame == null ? 0 : 1,
                    duration: const Duration(milliseconds: 200),
                    child: child,
                  ),
            errorBuilder: (context, _, _) => placeholder,
          ),
        );
      },
    );
    if (semanticLabel == null) return ExcludeSemantics(child: picture);
    return Semantics(
      label: semanticLabel,
      image: true,
      excludeSemantics: true,
      child: picture,
    );
  }

  Widget _frame(BuildContext context, Widget child) => ClipRRect(
    borderRadius: BorderRadius.circular(radius),
    child: ColoredBox(
      color: context.op.tint,
      child: SizedBox.expand(child: child),
    ),
  );
}
