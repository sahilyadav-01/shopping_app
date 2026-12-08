import 'package:flutter/material.dart';

import 'data/repositories/cart_repository.dart';
import 'data/repositories/product_repository.dart';
import 'data/services/catalog_service.dart';
import 'ui/app_shell.dart';
import 'ui/core/theme/app_theme.dart';
import 'ui/features/cart/view_models/cart_view_model.dart';
import 'ui/features/home/view_models/home_view_model.dart';

void main() {
  runApp(const ShoppingApp());
}

/// Root widget wiring repositories, view models, and Material 3 theme.
class ShoppingApp extends StatefulWidget {
  const ShoppingApp({super.key});

  @override
  State<ShoppingApp> createState() => _ShoppingAppState();
}

class _ShoppingAppState extends State<ShoppingApp> {
  late final HomeViewModel _homeViewModel;
  late final CartViewModel _cartViewModel;

  @override
  void initState() {
    super.initState();
    final productRepository = ProductRepository(
      catalogService: const CatalogService(),
    );
    final cartRepository = CartRepository();
    _homeViewModel = HomeViewModel(productRepository: productRepository);
    _cartViewModel = CartViewModel(cartRepository: cartRepository);
  }

  @override
  void dispose() {
    _homeViewModel.dispose();
    _cartViewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ShopSwift',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: AppShell(
        homeViewModel: _homeViewModel,
        cartViewModel: _cartViewModel,
      ),
    );
  }
}
