import 'package:flutter/foundation.dart';

import '../../../../data/repositories/product_repository.dart';
import '../../../../domain/models/product.dart';

/// ViewModel managing catalog filtering, sorting, delivery location, and favorites.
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

  ProductSortOption _sortOption = ProductSortOption.relevance;
  ProductSortOption get sortOption => _sortOption;

  String _deliveryLocation = 'Bengaluru 560001';
  String get deliveryLocation => _deliveryLocation;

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

  List<Product> get dealProducts => _productRepository
      .getProducts()
      .where((p) => p.hasDiscount)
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

  void selectSortOption(ProductSortOption option) {
    if (_sortOption == option) return;
    _sortOption = option;
    _applyFilters();
    notifyListeners();
  }

  void updateDeliveryLocation(String location) {
    if (location.trim().isEmpty) return;
    _deliveryLocation = location.trim();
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

  void resetSession() {
    _favoriteIds.clear();
    _selectedCategory = 'All';
    _searchQuery = '';
    _sortOption = ProductSortOption.relevance;
    _deliveryLocation = 'Bengaluru 560001';
    _applyFilters();
    notifyListeners();
  }

  void _applyFilters() {
    _products = _productRepository.filterProducts(
      category: _selectedCategory,
      query: _searchQuery,
      sort: _sortOption,
    );
  }
}
