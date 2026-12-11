import 'package:flutter/foundation.dart';

import '../../../../data/repositories/cart_repository.dart';
import '../../../../domain/models/cart_item.dart';
import '../../../../domain/models/order.dart';
import '../../../../domain/models/product.dart';

/// ViewModel managing shopping cart state, coupons, and checkout actions.
class CartViewModel extends ChangeNotifier {
  CartViewModel({required CartRepository cartRepository})
      : _cartRepository = cartRepository;

  final CartRepository _cartRepository;

  List<CartItem> get items => _cartRepository.items;
  List<Order> get orders => _cartRepository.orders;
  String? get appliedCoupon => _cartRepository.appliedCoupon;
  int get totalItemCount => _cartRepository.totalItemCount;
  double get subtotal => _cartRepository.subtotal;
  double get totalMrp => _cartRepository.totalMrp;
  double get productSavings => _cartRepository.productSavings;
  double get couponDiscount => _cartRepository.couponDiscount;
  double get shippingFee => _cartRepository.shippingFee;
  double get total => _cartRepository.total;
  double get totalSavings => _cartRepository.totalSavings;
  double get amountUntilFreeShipping => _cartRepository.amountUntilFreeShipping;
  double get freeShippingThreshold => CartRepository.freeShippingThreshold;
  int get maxQuantityPerItem => CartRepository.maxQuantityPerItem;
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

  String? applyCouponWithReason(String code) {
    final error = _cartRepository.applyCouponWithReason(code);
    if (error == null) {
      notifyListeners();
    }
    return error;
  }

  bool applyCoupon(String code) {
    final success = _cartRepository.applyCoupon(code);
    if (success) {
      notifyListeners();
    }
    return success;
  }

  void removeCoupon() {
    _cartRepository.removeCoupon();
    notifyListeners();
  }

  void clearCart() {
    _cartRepository.clear();
    notifyListeners();
  }

  void resetSession() {
    _cartRepository.resetSession();
    notifyListeners();
  }

  Order? checkout({
    String deliveryAddress = 'Bengaluru, 560001',
    String paymentMethod = 'UPI / Instant Pay',
  }) {
    final order = _cartRepository.placeOrder(
      deliveryAddress: deliveryAddress,
      paymentMethod: paymentMethod,
    );
    if (order != null) {
      notifyListeners();
    }
    return order;
  }
}
