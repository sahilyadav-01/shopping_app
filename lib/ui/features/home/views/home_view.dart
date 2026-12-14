import 'package:flutter/material.dart';

import '../../../../data/repositories/product_repository.dart';
import '../../../../domain/models/product.dart';
import '../../../core/widgets/product_visual.dart';
import '../../cart/view_models/cart_view_model.dart';
import '../../product_detail/views/product_detail_view.dart';
import '../../profile/view_models/profile_view_model.dart';
import '../view_models/home_view_model.dart';

/// Flipkart/Amazon-inspired marketplace home screen.
class HomeView extends StatefulWidget {
  const HomeView({
    super.key,
    required this.homeViewModel,
    required this.cartViewModel,
    this.profileViewModel,
    this.onNavigateToCart,
  });

  final HomeViewModel homeViewModel;
  final CartViewModel cartViewModel;
  final ProfileViewModel? profileViewModel;
  final VoidCallback? onNavigateToCart;

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  final TextEditingController _searchController = TextEditingController();
  final PageController _bannerController = PageController(viewportFraction: 0.92);
  int _bannerPage = 0;

  @override
  void dispose() {
    _searchController.dispose();
    _bannerController.dispose();
    super.dispose();
  }

  void _openProductDetail(Product product) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ProductDetailView(
          product: product,
          homeViewModel: widget.homeViewModel,
          cartViewModel: widget.cartViewModel,
          onBuyNow: widget.onNavigateToCart,
        ),
      ),
    );
  }

  void _quickAdd(Product product) {
    final beforeCount = widget.cartViewModel.totalItemCount;
    widget.cartViewModel.addToCart(product);
    final added = widget.cartViewModel.totalItemCount > beforeCount;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            added
                ? 'Added ${product.name} to cart'
                : 'Maximum quantity (${widget.cartViewModel.maxQuantityPerItem}) reached for ${product.name}',
          ),
          duration: const Duration(seconds: 2),
          action: widget.onNavigateToCart != null
              ? SnackBarAction(
                  label: 'VIEW CART',
                  onPressed: widget.onNavigateToCart!,
                )
              : null,
        ),
      );
  }

  Future<void> _showLocationPicker() async {
    final savedAddresses = widget.profileViewModel?.addresses ?? const [];
    const fallbackLocations = <String>[
      'Bengaluru 560001',
      'Mumbai 400001',
      'New Delhi 110001',
      'Hyderabad 500001',
    ];
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        return SafeArea(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Padding(
                  padding: EdgeInsets.fromLTRB(20, 4, 20, 8),
                  child: Text(
                    'Choose your delivery location',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                if (savedAddresses.isNotEmpty)
                  ...savedAddresses.map((addr) {
                    final isSelected = addr.isDefault;
                  return ListTile(
                    leading: Icon(
                      Icons.location_on_rounded,
                      color: isSelected
                          ? Theme.of(context).colorScheme.primary
                          : null,
                    ),
                    title: Text('${addr.label} • ${addr.shortLocation}'),
                    subtitle: Text(addr.street),
                    trailing: isSelected
                        ? Icon(
                            Icons.check_circle_rounded,
                            color: Theme.of(context).colorScheme.primary,
                          )
                        : null,
                    onTap: () {
                      widget.profileViewModel?.selectDefaultAddress(addr.id);
                      Navigator.of(sheetContext).pop();
                    },
                  );
                })
              else
                ...fallbackLocations.map((loc) {
                  final isSelected =
                      loc == widget.homeViewModel.deliveryLocation;
                  return ListTile(
                    leading: Icon(
                      Icons.location_on_rounded,
                      color: isSelected
                          ? Theme.of(context).colorScheme.primary
                          : null,
                    ),
                    title: Text(loc),
                    trailing: isSelected
                        ? Icon(
                            Icons.check_circle_rounded,
                            color: Theme.of(context).colorScheme.primary,
                          )
                        : null,
                    onTap: () {
                      widget.homeViewModel.updateDeliveryLocation(loc);
                      Navigator.of(sheetContext).pop();
                    },
                  );
                }),
              const SizedBox(height: 8),
            ],
          ),
          ),
        );
      },
    );
  }

  Future<void> _showSortSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 4, 20, 8),
                child: Text(
                  'Sort By',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              ...ProductSortOption.values.map((option) {
                final isSelected = option == widget.homeViewModel.sortOption;
                return ListTile(
                  title: Text(option.label),
                  trailing: isSelected
                      ? Icon(
                          Icons.radio_button_checked_rounded,
                          color: Theme.of(context).colorScheme.primary,
                        )
                      : const Icon(Icons.radio_button_off_rounded),
                  onTap: () {
                    widget.homeViewModel.selectSortOption(option);
                    Navigator.of(sheetContext).pop();
                  },
                );
              }),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  IconData _categoryIcon(String category) {
    switch (category) {
      case 'Electronics':
        return Icons.devices_rounded;
      case 'Footwear':
        return Icons.directions_run_rounded;
      case 'Fashion':
        return Icons.checkroom_rounded;
      case 'Home':
        return Icons.chair_rounded;
      case 'Accessories':
        return Icons.watch_rounded;
      default:
        return Icons.grid_view_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
        title: Row(
          children: <Widget>[
            const Icon(Icons.shopping_bag_rounded, size: 24),
            const SizedBox(width: 8),
            const Text(
              'ShopSwift',
              style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: -0.3),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: const Color(0xFFFFC107),
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Text(
                'PLUS',
                style: TextStyle(
                  color: Colors.black87,
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ],
        ),
        actions: <Widget>[
          IconButton(
            tooltip: 'Sort products',
            icon: const Icon(Icons.sort_rounded),
            onPressed: _showSortSheet,
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: widget.homeViewModel,
        builder: (context, _) {
          final products = widget.homeViewModel.products;
          final isFiltering = widget.homeViewModel.searchQuery.isNotEmpty ||
              widget.homeViewModel.selectedCategory != 'All';

          return CustomScrollView(
            slivers: <Widget>[
              // Delivery Location Strip (Amazon/Flipkart style)
              SliverToBoxAdapter(
                child: InkWell(
                  onTap: _showLocationPicker,
                  child: Container(
                    color: theme.colorScheme.primary.withAlpha(22),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: Row(
                      children: <Widget>[
                        Icon(
                          Icons.location_on_outlined,
                          size: 16,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'Deliver to ${widget.homeViewModel.deliveryLocation}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Icon(
                          Icons.keyboard_arrow_down_rounded,
                          size: 18,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Search Bar
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
                  child: TextField(
                    key: const Key('search_field'),
                    controller: _searchController,
                    onChanged: widget.homeViewModel.updateSearchQuery,
                    decoration: InputDecoration(
                      hintText: 'Search products, brands and more...',
                      prefixIcon: const Icon(Icons.search_rounded),
                      contentPadding: const EdgeInsets.symmetric(vertical: 12),
                      suffixIcon: widget.homeViewModel.searchQuery.isNotEmpty
                          ? IconButton(
                              key: const Key('clear_search_btn'),
                              icon: const Icon(Icons.clear_rounded),
                              onPressed: () {
                                _searchController.clear();
                                widget.homeViewModel.updateSearchQuery('');
                              },
                            )
                          : null,
                    ),
                  ),
                ),
              ),

              // Quick Category Icon Strip
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 86,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    scrollDirection: Axis.horizontal,
                    itemCount: widget.homeViewModel.categories.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 14),
                    itemBuilder: (context, index) {
                      final category = widget.homeViewModel.categories[index];
                      final isSelected =
                          category == widget.homeViewModel.selectedCategory;
                      return GestureDetector(
                        onTap: () =>
                            widget.homeViewModel.selectCategory(category),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              width: 50,
                              height: 50,
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? theme.colorScheme.primary
                                    : theme.colorScheme.primaryContainer
                                        .withAlpha(120),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                _categoryIcon(category),
                                size: 22,
                                color: isSelected
                                    ? theme.colorScheme.onPrimary
                                    : theme.colorScheme.primary,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              category,
                              style: theme.textTheme.labelSmall?.copyWith(
                                fontWeight: isSelected
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: isSelected
                                    ? theme.colorScheme.primary
                                    : theme.colorScheme.onSurface,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),

              // Promo Hero Carousel & Deals of the Day (shown on main feed)
              if (!isFiltering) ...<Widget>[
                SliverToBoxAdapter(
                  child: Column(
                    children: <Widget>[
                      const SizedBox(height: 6),
                      SizedBox(
                        height: 144,
                        child: PageView(
                          controller: _bannerController,
                          onPageChanged: (i) => setState(() => _bannerPage = i),
                          children: const <Widget>[
                            _PromoBannerCard(
                              tag: 'MEGA SALE',
                              title: 'Up to 30% Off Top Tech',
                              subtitle: 'Extra 10% off with code SAVE10',
                              colors: <Color>[
                                Color(0xFF1E3A8A),
                                Color(0xFF3B82F6),
                              ],
                              icon: Icons.headphones_rounded,
                            ),
                            _PromoBannerCard(
                              tag: 'EXPRESS',
                              title: 'Free Next-Day Delivery',
                              subtitle: 'On orders above \$150 • Easy returns',
                              colors: <Color>[
                                Color(0xFF0F766E),
                                Color(0xFF14B8A6),
                              ],
                              icon: Icons.local_shipping_rounded,
                            ),
                            _PromoBannerCard(
                              tag: 'WELCOME',
                              title: 'Flat \$20 Off First Order',
                              subtitle: 'Use coupon WELCOME20 on orders \$100+',
                              colors: <Color>[
                                Color(0xFF7C2D12),
                                Color(0xFFEA580C),
                              ],
                              icon: Icons.confirmation_number_rounded,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List<Widget>.generate(3, (index) {
                          final active = index == _bannerPage;
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            width: active ? 18 : 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: active
                                  ? theme.colorScheme.primary
                                  : theme.colorScheme.outlineVariant,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          );
                        }),
                      ),
                    ],
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: Row(
                      children: <Widget>[
                        const Icon(
                          Icons.bolt_rounded,
                          color: Color(0xFFE65100),
                          size: 20,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Deals of the Day',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF3E0),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            'Limited Time',
                            style: TextStyle(
                              color: Color(0xFFE65100),
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 168,
                    child: ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      scrollDirection: Axis.horizontal,
                      itemCount: widget.homeViewModel.dealProducts.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 10),
                      itemBuilder: (context, index) {
                        final deal = widget.homeViewModel.dealProducts[index];
                        return SizedBox(
                          width: 132,
                          child: Card(
                            clipBehavior: Clip.antiAlias,
                            child: InkWell(
                              onTap: () => _openProductDetail(deal),
                              child: Padding(
                                padding: const EdgeInsets.all(8),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Expanded(
                                      child: Stack(
                                        children: <Widget>[
                                          Positioned.fill(
                                            child: ProductVisual(
                                              product: deal,
                                              iconSize: 32,
                                              borderRadius: 10,
                                            ),
                                          ),
                                          Positioned(
                                            top: 4,
                                            left: 4,
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 5,
                                                vertical: 2,
                                              ),
                                              decoration: BoxDecoration(
                                                color: theme.colorScheme.error,
                                                borderRadius:
                                                    BorderRadius.circular(4),
                                              ),
                                              child: Text(
                                                '${deal.discountPercent}% OFF',
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 9,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      deal.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.labelMedium
                                          ?.copyWith(fontWeight: FontWeight.w600),
                                    ),
                                    Text(
                                      '\$${deal.price.toStringAsFixed(2)}',
                                      style: theme.textTheme.labelLarge
                                          ?.copyWith(
                                        fontWeight: FontWeight.bold,
                                        color: const Color(0xFF16A34A),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],

              // Results + Sort Header
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
                  child: Row(
                    children: <Widget>[
                      Text(
                        isFiltering
                            ? '${products.length} result(s)'
                            : 'Recommended for You',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const Spacer(),
                      TextButton.icon(
                        onPressed: _showSortSheet,
                        icon: const Icon(Icons.swap_vert_rounded, size: 18),
                        label: Text(widget.homeViewModel.sortOption.label),
                      ),
                    ],
                  ),
                ),
              ),

              if (products.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(
                          Icons.search_off_rounded,
                          size: 56,
                          color: theme.colorScheme.outline,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'No products match your search',
                          style: theme.textTheme.titleMedium,
                        ),
                      ],
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  sliver: SliverLayoutBuilder(
                    builder: (context, constraints) {
                      final width = constraints.crossAxisExtent;
                      final crossAxisCount = width >= 900
                          ? 4
                          : width >= 600
                              ? 3
                              : 2;
                      return SliverGrid(
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: crossAxisCount,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: width >= 600 ? 0.68 : 0.56,
                        ),
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final product = products[index];
                            final isFav =
                                widget.homeViewModel.isFavorite(product.id);
                            return _ProductCard(
                              product: product,
                              isFavorite: isFav,
                              onTap: () => _openProductDetail(product),
                              onToggleFavorite: () => widget.homeViewModel
                                  .toggleFavorite(product.id),
                              onQuickAdd: () => _quickAdd(product),
                            );
                          },
                          childCount: products.length,
                        ),
                      );
                    },
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _PromoBannerCard extends StatelessWidget {
  const _PromoBannerCard({
    required this.tag,
    required this.title,
    required this.subtitle,
    required this.colors,
    required this.icon,
  });

  final String tag;
  final String title;
  final String subtitle;
  final List<Color> colors;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(right: 10),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.white.withAlpha(45),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    tag,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.6,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: Colors.white.withAlpha(225),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: Colors.white.withAlpha(35),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: Colors.white, size: 30),
          ),
        ],
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({
    required this.product,
    required this.isFavorite,
    required this.onTap,
    required this.onToggleFavorite,
    required this.onQuickAdd,
  });

  final Product product;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onToggleFavorite;
  final VoidCallback onQuickAdd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Stack(
                  children: <Widget>[
                    Positioned.fill(
                      child: ProductVisual(product: product, iconSize: 44),
                    ),
                    if (product.hasDiscount)
                      Positioned(
                        top: 8,
                        left: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.error,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            '-${product.discountPercent}%',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.onError,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    Positioned(
                      top: 4,
                      right: 4,
                      child: IconButton(
                        key: Key('fav_btn_${product.id}'),
                        style: IconButton.styleFrom(
                          backgroundColor:
                              theme.colorScheme.surface.withAlpha(220),
                          minimumSize: const Size(32, 32),
                          padding: EdgeInsets.zero,
                        ),
                        icon: Icon(
                          isFavorite
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          size: 18,
                          color: isFavorite
                              ? theme.colorScheme.error
                              : theme.colorScheme.onSurfaceVariant,
                        ),
                        onPressed: onToggleFavorite,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                product.brand,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                product.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: <Widget>[
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: const Color(0xFF16A34A),
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          product.rating.toStringAsFixed(1),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 2),
                        const Icon(
                          Icons.star_rounded,
                          size: 11,
                          color: Colors.white,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    '(${product.reviewCount})',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  if (product.isExpressDelivery) ...<Widget>[
                    const Spacer(),
                    Icon(
                      Icons.verified_rounded,
                      size: 15,
                      color: theme.colorScheme.primary,
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 4),
              Text(
                product.deliveryEstimate,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: const Color(0xFF15803D),
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        '\$${product.price.toStringAsFixed(2)}',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      if (product.hasDiscount)
                        Text(
                          '\$${product.originalPrice!.toStringAsFixed(2)}',
                          style: theme.textTheme.labelSmall?.copyWith(
                            decoration: TextDecoration.lineThrough,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                  IconButton.filledTonal(
                    key: Key('quick_add_${product.id}'),
                    onPressed: onQuickAdd,
                    icon: const Icon(Icons.add_shopping_cart_rounded, size: 18),
                    tooltip: 'Add to cart',
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
