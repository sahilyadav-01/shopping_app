import '../../domain/models/product.dart';
import '../services/catalog_service.dart';

/// Supported sort orders for the marketplace catalog.
enum ProductSortOption {
  relevance('Relevance'),
  priceLowToHigh('Price: Low to High'),
  priceHighToLow('Price: High to Low'),
  topRated('Top Rated');

  const ProductSortOption(this.label);
  final String label;
}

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
    ProductSortOption sort = ProductSortOption.relevance,
  }) {
    final normalizedQuery = query.trim().toLowerCase();
    final filtered = getProducts().where((product) {
      final matchesCategory =
          category == 'All' || product.category == category;
      if (!matchesCategory) return false;
      if (normalizedQuery.isEmpty) return true;
      return product.name.toLowerCase().contains(normalizedQuery) ||
          product.brand.toLowerCase().contains(normalizedQuery) ||
          product.category.toLowerCase().contains(normalizedQuery) ||
          product.description.toLowerCase().contains(normalizedQuery);
    }).toList();

    switch (sort) {
      case ProductSortOption.relevance:
        break;
      case ProductSortOption.priceLowToHigh:
        filtered.sort((a, b) => a.price.compareTo(b.price));
      case ProductSortOption.priceHighToLow:
        filtered.sort((a, b) => b.price.compareTo(a.price));
      case ProductSortOption.topRated:
        filtered.sort((a, b) => b.rating.compareTo(a.rating));
    }

    return filtered;
  }
}
