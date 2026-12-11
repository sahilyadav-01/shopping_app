import 'package:flutter/material.dart';

import '../../../../domain/models/product.dart';
import '../../../core/widgets/product_visual.dart';
import '../../cart/view_models/cart_view_model.dart';
import '../../home/view_models/home_view_model.dart';

/// Amazon/Flipkart-style product detail page with offers, highlights, and Buy Now.
class ProductDetailView extends StatefulWidget {
  const ProductDetailView({
    super.key,
    required this.product,
    required this.homeViewModel,
    required this.cartViewModel,
    this.onBuyNow,
  });

  final Product product;
  final HomeViewModel homeViewModel;
  final CartViewModel cartViewModel;
  final VoidCallback? onBuyNow;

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
    final beforeCount = widget.cartViewModel.totalItemCount;
    widget.cartViewModel.addToCart(
      widget.product,
      quantity: _quantity,
      variant: _selectedVariant,
    );
    final added = widget.cartViewModel.totalItemCount - beforeCount;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            added > 0
                ? 'Added $added x ${widget.product.name} to cart'
                : 'Maximum quantity (${widget.cartViewModel.maxQuantityPerItem}) reached for ${widget.product.name}',
          ),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  void _buyNow() {
    widget.cartViewModel.addToCart(
      widget.product,
      quantity: _quantity,
      variant: _selectedVariant,
    );
    Navigator.of(context).pop();
    widget.onBuyNow?.call();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final product = widget.product;

    return Scaffold(
      appBar: AppBar(
        title: Text(product.brand),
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
          Stack(
            children: <Widget>[
              SizedBox(
                height: 270,
                child: ProductVisual(
                  product: product,
                  iconSize: 84,
                  borderRadius: 20,
                ),
              ),
              if (product.hasDiscount)
                Positioned(
                  top: 12,
                  left: 12,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.error,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${product.discountPercent}% OFF',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: <Widget>[
              Text(
                product.brand.toUpperCase(),
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                ),
              ),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFF16A34A),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      product.rating.toStringAsFixed(1),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(width: 3),
                    const Icon(Icons.star_rounded,
                        size: 13, color: Colors.white),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Text(
                '${product.reviewCount} ratings',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            product.name,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: <Widget>[
              Text(
                '\$${product.price.toStringAsFixed(2)}',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: theme.colorScheme.onSurface,
                ),
              ),
              if (product.hasDiscount) ...<Widget>[
                const SizedBox(width: 10),
                Text(
                  '\$${product.originalPrice!.toStringAsFixed(2)}',
                  style: theme.textTheme.titleMedium?.copyWith(
                    decoration: TextDecoration.lineThrough,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  'Save \$${product.savings.toStringAsFixed(2)}',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: const Color(0xFF16A34A),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 16),

          // Delivery & Offers Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: <Widget>[
                  _InfoRow(
                    icon: Icons.local_shipping_outlined,
                    iconColor: const Color(0xFF16A34A),
                    text: product.deliveryEstimate,
                  ),
                  const Divider(height: 18),
                  const _InfoRow(
                    icon: Icons.local_offer_outlined,
                    iconColor: Color(0xFFE65100),
                    text: 'Use code SAVE10 for 10% off or WELCOME20 (\$100+)',
                  ),
                  const Divider(height: 18),
                  const _InfoRow(
                    icon: Icons.autorenew_rounded,
                    iconColor: Color(0xFF1E3A8A),
                    text: '7-Day Replacement & Cash on Delivery available',
                  ),
                ],
              ),
            ),
          ),

          if (product.variants.isNotEmpty) ...<Widget>[
            const SizedBox(height: 20),
            Text(
              'Select Option',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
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
                  fontWeight: FontWeight.w700,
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
                onPressed: _quantity < widget.cartViewModel.maxQuantityPerItem
                    ? () => setState(() => _quantity++)
                    : null,
                icon: const Icon(Icons.add_rounded),
              ),
            ],
          ),

          if (product.highlights.isNotEmpty) ...<Widget>[
            const SizedBox(height: 20),
            Text(
              'Highlights',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            ...product.highlights.map(
              (point) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Icon(
                      Icons.check_circle_outline_rounded,
                      size: 16,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        point,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],

          const SizedBox(height: 16),
          Text(
            'Product Description',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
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
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            border: Border(
              top: BorderSide(color: theme.colorScheme.outlineVariant),
            ),
          ),
          child: Row(
            children: <Widget>[
              Expanded(
                child: OutlinedButton.icon(
                  key: const Key('detail_add_to_cart_btn'),
                  onPressed: _addToCart,
                  icon: const Icon(Icons.add_shopping_cart_rounded, size: 18),
                  label: const Text(
                    'Add to Cart',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  key: const Key('detail_buy_now_btn'),
                  onPressed: _buyNow,
                  icon: const Icon(Icons.flash_on_rounded, size: 18),
                  label: Text(
                    'Buy Now • \$${(product.price * _quantity).toStringAsFixed(0)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.iconColor,
    required this.text,
  });

  final IconData icon;
  final Color iconColor;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Icon(icon, size: 20, color: iconColor),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
        ),
      ],
    );
  }
}
