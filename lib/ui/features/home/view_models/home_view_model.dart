import 'package:flutter/foundation.dart';

import '../../../../data/repositories/product_repository.dart';
import '../../../../domain/models/product.dart';

/// ViewModel managing catalog filtering, search, and favorite products.
class HomeViewModel extends ChangeNotifier {
  HomeViewModel({required ProductRepository productRepository})
      : _productRepository = productRepository {
    _categories = _productRepository.getCategories();
    _applyFilters();
  }

  final ProductRepository _productRepository;

  late final List<String> _categories;
  List<String> get categories => _categories;

  String _selectedCategory = 'All';
  String get selectedCategory => _selectedCategory;

  String _searchQuery = '';
  String get searchQuery => _searchQuery;

  List<Product> _products = <Product>[];
  List<Product> get products => _products;

  final Set<String> _favoriteIds = <String>{};
  Set<String> get favoriteIds => Set<String>.unmodifiable(_favoriteIds);

  List<Product> get favoriteProducts => _productRepository
      .getProducts()
      .where((p) => _favoriteIds.contains(p.id))
      .toList();

  List<Product> get featuredProducts => _productRepository
      .getProducts()
      .where((p) => p.isFeatured)
      .toList();

  bool isFavorite(String productId) => _favoriteIds.contains(productId);

  void selectCategory(String category) {
    if (_selectedCategory == category) return;
    _selectedCategory = category;
    _applyFilters();
    notifyListeners();
  }

  void updateSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    _applyFilters();
    notifyListeners();
  }

  void toggleFavorite(String productId) {
    if (_favoriteIds.contains(productId)) {
      _favoriteIds.remove(productId);
    } else {
      _favoriteIds.add(productId);
    }
    notifyListeners();
  }

  void _applyFilters() {
    _products = _productRepository.filterProducts(
      category: _selectedCategory,
      query: _searchQuery,
    );
  }
}
