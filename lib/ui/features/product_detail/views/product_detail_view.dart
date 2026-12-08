import 'package:flutter/material.dart';

import '../../../../domain/models/product.dart';
import '../../../core/widgets/product_visual.dart';
import '../../cart/view_models/cart_view_model.dart';
import '../../home/view_models/home_view_model.dart';

/// Product detail screen with variant selection, quantity picker, and add-to-cart.
class ProductDetailView extends StatefulWidget {
  const ProductDetailView({
    super.key,
    required this.product,
    required this.homeViewModel,
    required this.cartViewModel,
  });

  final Product product;
  final HomeViewModel homeViewModel;
  final CartViewModel cartViewModel;

  @override
  State<ProductDetailView> createState() => _ProductDetailViewState();
}

class _ProductDetailViewState extends State<ProductDetailView> {
  late String? _selectedVariant;
  int _quantity = 1;

  @override
  void initState() {
    super.initState();
    _selectedVariant = widget.product.variants.isNotEmpty
        ? widget.product.variants.first
        : null;
  }

  void _addToCart() {
    widget.cartViewModel.addToCart(
      widget.product,
      quantity: _quantity,
      variant: _selectedVariant,
    );
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'Added $_quantity x ${widget.product.name} to cart',
          ),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final product = widget.product;

    return Scaffold(
      appBar: AppBar(
        title: Text(product.category),
        actions: <Widget>[
          ListenableBuilder(
            listenable: widget.homeViewModel,
            builder: (context, _) {
              final isFav = widget.homeViewModel.isFavorite(product.id);
              return IconButton(
                icon: Icon(
                  isFav
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  color: isFav ? theme.colorScheme.error : null,
                ),
                onPressed: () =>
                    widget.homeViewModel.toggleFavorite(product.id),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          SizedBox(
            height: 240,
            child: ProductVisual(
              product: product,
              iconSize: 84,
              borderRadius: 20,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Text(
                  product.name,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  Text(
                    '\$${product.price.toStringAsFixed(2)}',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  if (product.hasDiscount)
                    Text(
                      '\$${product.originalPrice!.toStringAsFixed(2)}',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        decoration: TextDecoration.lineThrough,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              Icon(Icons.star_rounded, size: 18, color: Colors.amber[700]),
              const SizedBox(width: 4),
              Text(
                '${product.rating.toStringAsFixed(1)} (${product.reviewCount} reviews)',
                style: theme.textTheme.bodyMedium,
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            'Description',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            product.description,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              height: 1.5,
            ),
          ),
          if (product.variants.isNotEmpty) ...<Widget>[
            const SizedBox(height: 20),
            Text(
              'Select Option',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: product.variants.map((variant) {
                return ChoiceChip(
                  label: Text(variant),
                  selected: _selectedVariant == variant,
                  onSelected: (_) => setState(() => _selectedVariant = variant),
                );
              }).toList(),
            ),
          ],
          const SizedBox(height: 20),
          Row(
            children: <Widget>[
              Text(
                'Quantity',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              IconButton.outlined(
                onPressed: _quantity > 1
                    ? () => setState(() => _quantity--)
                    : null,
                icon: const Icon(Icons.remove_rounded),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Text(
                  '$_quantity',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              IconButton.outlined(
                onPressed: () => setState(() => _quantity++),
                icon: const Icon(Icons.add_rounded),
              ),
            ],
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton.icon(
            key: const Key('detail_add_to_cart_btn'),
            onPressed: _addToCart,
            icon: const Icon(Icons.shopping_bag_rounded),
            label: Text(
              'Add to Cart • \$${(product.price * _quantity).toStringAsFixed(2)}',
            ),
          ),
        ),
      ),
    );
  }
}
