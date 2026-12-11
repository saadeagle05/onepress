/// A curated set of products shown on the home page.
class ProductCollection {
  const ProductCollection({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.productIds,
  });

  final String id;
  final String title;
  final String subtitle;
  final List<String> productIds;
}
