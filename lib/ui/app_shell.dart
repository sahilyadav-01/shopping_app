import 'package:flutter/material.dart';

import 'features/cart/view_models/cart_view_model.dart';
import 'features/cart/views/cart_view.dart';
import 'features/favorites/views/favorites_view.dart';
import 'features/home/view_models/home_view_model.dart';
import 'features/home/views/home_view.dart';
import 'features/orders/views/orders_view.dart';

/// Root navigation shell hosting the bottom navigation tabs.
class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.homeViewModel,
    required this.cartViewModel,
  });

  final HomeViewModel homeViewModel;
  final CartViewModel cartViewModel;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _currentIndex = 0;

  void _switchTab(int index) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      HomeView(
        homeViewModel: widget.homeViewModel,
        cartViewModel: widget.cartViewModel,
        onNavigateToCart: () => _switchTab(2),
      ),
      FavoritesView(
        homeViewModel: widget.homeViewModel,
        cartViewModel: widget.cartViewModel,
      ),
      CartView(cartViewModel: widget.cartViewModel),
      OrdersView(cartViewModel: widget.cartViewModel),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: pages,
      ),
      bottomNavigationBar: ListenableBuilder(
        listenable: widget.cartViewModel,
        builder: (context, _) {
          final cartCount = widget.cartViewModel.totalItemCount;
          return NavigationBar(
            selectedIndex: _currentIndex,
            onDestinationSelected: _switchTab,
            destinations: <NavigationDestination>[
              const NavigationDestination(
                icon: Icon(Icons.storefront_outlined),
                selectedIcon: Icon(Icons.storefront_rounded),
                label: 'Shop',
              ),
              const NavigationDestination(
                icon: Icon(Icons.favorite_outline_rounded),
                selectedIcon: Icon(Icons.favorite_rounded),
                label: 'Favorites',
              ),
              NavigationDestination(
                icon: Badge(
                  isLabelVisible: cartCount > 0,
                  label: Text('$cartCount'),
                  child: const Icon(Icons.shopping_cart_outlined),
                ),
                selectedIcon: Badge(
                  isLabelVisible: cartCount > 0,
                  label: Text('$cartCount'),
                  child: const Icon(Icons.shopping_cart_rounded),
                ),
                label: 'Cart',
              ),
              const NavigationDestination(
                icon: Icon(Icons.receipt_long_outlined),
                selectedIcon: Icon(Icons.receipt_long_rounded),
                label: 'Orders',
              ),
            ],
          );
        },
      ),
    );
  }
}
