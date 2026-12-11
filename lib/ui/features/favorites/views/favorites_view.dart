import 'package:flutter/material.dart';

import '../../../core/widgets/product_visual.dart';
import '../../cart/view_models/cart_view_model.dart';
import '../../home/view_models/home_view_model.dart';
import '../../product_detail/views/product_detail_view.dart';

/// Wishlist screen displaying favorited products.
class FavoritesView extends StatelessWidget {
  const FavoritesView({
    super.key,
    required this.homeViewModel,
    required this.cartViewModel,
    this.onNavigateToCart,
  });

  final HomeViewModel homeViewModel;
  final CartViewModel cartViewModel;
  final VoidCallback? onNavigateToCart;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Favorites',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: ListenableBuilder(
        listenable: homeViewModel,
        builder: (context, _) {
          final favorites = homeViewModel.favoriteProducts;
          if (favorites.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(
                    Icons.favorite_border_rounded,
                    size: 64,
                    color: theme.colorScheme.outline,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'No favorites yet',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Tap the heart icon on any product to save it here.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: favorites.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final product = favorites[index];
              return Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.all(12),
                  leading: SizedBox(
                    width: 56,
                    height: 56,
                    child: ProductVisual(product: product, iconSize: 28),
                  ),
                  title: Text(
                    product.name,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text('\$${product.price.toStringAsFixed(2)}'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      IconButton(
                        tooltip: 'Add to cart',
                        icon: const Icon(Icons.add_shopping_cart_rounded),
                        onPressed: () {
                          final beforeCount = cartViewModel.totalItemCount;
                          cartViewModel.addToCart(product);
                          final added = cartViewModel.totalItemCount > beforeCount;
                          ScaffoldMessenger.of(context)
                            ..hideCurrentSnackBar()
                            ..showSnackBar(
                              SnackBar(
                                content: Text(
                                  added
                                      ? 'Added ${product.name} to cart'
                                      : 'Maximum quantity (${cartViewModel.maxQuantityPerItem}) reached for ${product.name}',
                                ),
                                duration: const Duration(seconds: 2),
                                action: onNavigateToCart != null
                                    ? SnackBarAction(
                                        label: 'VIEW CART',
                                        onPressed: onNavigateToCart!,
                                      )
                                    : null,
                              ),
                            );
                        },
                      ),
                      IconButton(
                        tooltip: 'Remove from favorites',
                        icon: Icon(
                          Icons.favorite_rounded,
                          color: theme.colorScheme.error,
                        ),
                        onPressed: () =>
                            homeViewModel.toggleFavorite(product.id),
                      ),
                    ],
                  ),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => ProductDetailView(
                          product: product,
                          homeViewModel: homeViewModel,
                          cartViewModel: cartViewModel,
                          onBuyNow: onNavigateToCart,
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
