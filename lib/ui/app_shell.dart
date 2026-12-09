import 'package:flutter/material.dart';

import 'features/auth/views/login_view.dart';
import 'features/cart/view_models/cart_view_model.dart';
import 'features/cart/views/cart_view.dart';
import 'features/favorites/views/favorites_view.dart';
import 'features/home/view_models/home_view_model.dart';
import 'features/home/views/home_view.dart';
import 'features/orders/views/orders_view.dart';
import 'features/profile/view_models/profile_view_model.dart';
import 'features/profile/views/profile_view.dart';

/// Root navigation shell hosting login gate and the 5-tab marketplace UI.
class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.homeViewModel,
    required this.cartViewModel,
    required this.profileViewModel,
  });

  final HomeViewModel homeViewModel;
  final CartViewModel cartViewModel;
  final ProfileViewModel profileViewModel;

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
    return ListenableBuilder(
      listenable: widget.profileViewModel,
      builder: (context, _) {
        if (widget.profileViewModel.shouldShowLoginGate) {
          _currentIndex = 0;
          return LoginView(profileViewModel: widget.profileViewModel);
        }

        final pages = <Widget>[
          HomeView(
            homeViewModel: widget.homeViewModel,
            cartViewModel: widget.cartViewModel,
            profileViewModel: widget.profileViewModel,
            onNavigateToCart: () => _switchTab(2),
          ),
          FavoritesView(
            homeViewModel: widget.homeViewModel,
            cartViewModel: widget.cartViewModel,
            onNavigateToCart: () => _switchTab(2),
          ),
          CartView(
            cartViewModel: widget.cartViewModel,
            profileViewModel: widget.profileViewModel,
          ),
          OrdersView(cartViewModel: widget.cartViewModel),
          ProfileView(
            profileViewModel: widget.profileViewModel,
            homeViewModel: widget.homeViewModel,
            cartViewModel: widget.cartViewModel,
            onOpenOrders: () => _switchTab(3),
            onOpenWishlist: () => _switchTab(1),
          ),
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
                  const NavigationDestination(
                    icon: Icon(Icons.person_outline_rounded),
                    selectedIcon: Icon(Icons.person_rounded),
                    label: 'Account',
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}
