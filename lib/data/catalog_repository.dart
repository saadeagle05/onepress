import 'models/collection.dart';
import 'models/product.dart';

/// The whole catalogue at once: what the home page, text search and the
/// Outfit Builder work from. `ProductService` (lib/services/product_service.dart)
/// adds pages, counts and single products on top.
abstract interface class CatalogRepository {
  Future<List<Product>> fetchProducts();
  Future<List<ProductCollection>> fetchCollections();
}
