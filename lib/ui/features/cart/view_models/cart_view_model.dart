import 'package:flutter/foundation.dart';

import '../../../../data/repositories/cart_repository.dart';
import '../../../../domain/models/cart_item.dart';
import '../../../../domain/models/order.dart';
import '../../../../domain/models/product.dart';

/// ViewModel managing shopping cart state and checkout actions.
class CartViewModel extends ChangeNotifier {
  CartViewModel({required CartRepository cartRepository})
      : _cartRepository = cartRepository;

  final CartRepository _cartRepository;

  List<CartItem> get items => _cartRepository.items;
  List<Order> get orders => _cartRepository.orders;
  int get totalItemCount => _cartRepository.totalItemCount;
  double get subtotal => _cartRepository.subtotal;
  double get shippingFee => _cartRepository.shippingFee;
  double get total => _cartRepository.total;
  double get amountUntilFreeShipping => _cartRepository.amountUntilFreeShipping;
  double get freeShippingThreshold => CartRepository.freeShippingThreshold;
  bool get isEmpty => _cartRepository.items.isEmpty;

  void addToCart(Product product, {int quantity = 1, String? variant}) {
    _cartRepository.addItem(product, quantity: quantity, variant: variant);
    notifyListeners();
  }

  void incrementQuantity(CartItem item) {
    _cartRepository.updateQuantity(item.key, item.quantity + 1);
    notifyListeners();
  }

  void decrementQuantity(CartItem item) {
    _cartRepository.updateQuantity(item.key, item.quantity - 1);
    notifyListeners();
  }

  void removeItem(CartItem item) {
    _cartRepository.removeItem(item.key);
    notifyListeners();
  }

  void clearCart() {
    _cartRepository.clear();
    notifyListeners();
  }

  Order? checkout() {
    final order = _cartRepository.placeOrder();
    if (order != null) {
      notifyListeners();
    }
    return order;
  }
}
