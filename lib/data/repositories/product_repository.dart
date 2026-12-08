import '../../domain/models/product.dart';
import '../services/catalog_service.dart';

/// Repository acting as the single source of truth for product catalog queries.
class ProductRepository {
  ProductRepository({CatalogService? catalogService})
      : _catalogService = catalogService ?? const CatalogService();

  final CatalogService _catalogService;
  List<Product>? _cachedProducts;

  List<Product> getProducts() {
    _cachedProducts ??= _catalogService.fetchProducts();
    return List<Product>.unmodifiable(_cachedProducts!);
  }

  List<String> getCategories() {
    final categories = getProducts().map((p) => p.category).toSet().toList()
      ..sort();
    return <String>['All', ...categories];
  }

  List<Product> filterProducts({
    String category = 'All',
    String query = '',
  }) {
    final normalizedQuery = query.trim().toLowerCase();
    return getProducts().where((product) {
      final matchesCategory =
          category == 'All' || product.category == category;
      if (!matchesCategory) return false;
      if (normalizedQuery.isEmpty) return true;
      return product.name.toLowerCase().contains(normalizedQuery) ||
          product.category.toLowerCase().contains(normalizedQuery) ||
          product.description.toLowerCase().contains(normalizedQuery);
    }).toList();
  }
}
