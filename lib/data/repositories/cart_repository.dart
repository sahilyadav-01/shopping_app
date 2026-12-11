import '../../domain/models/cart_item.dart';
import '../../domain/models/order.dart';
import '../../domain/models/product.dart';

/// Repository managing shopping cart items, promo coupons, and order history.
class CartRepository {
  static const double freeShippingThreshold = 150.0;
  static const double standardShippingFee = 9.99;
  static const int maxQuantityPerItem = 10;

  final List<CartItem> _items = <CartItem>[];
  final List<Order> _orders = <Order>[];
  final Set<String> _usedCoupons = <String>{};
  int _orderSequence = 1001;
  String? _appliedCoupon;

  List<CartItem> get items => List<CartItem>.unmodifiable(_items);
  List<Order> get orders => List<Order>.unmodifiable(_orders);
  String? get appliedCoupon => _appliedCoupon;
  Set<String> get usedCoupons => Set<String>.unmodifiable(_usedCoupons);

  int get totalItemCount =>
      _items.fold<int>(0, (sum, item) => sum + item.quantity);

  static double _roundCents(double value) => (value * 100).round() / 100.0;

  double get subtotal => _roundCents(
        _items.fold<double>(0.0, (sum, item) => sum + item.totalPrice),
      );

  double get totalMrp => _roundCents(
        _items.fold<double>(
          0.0,
          (sum, item) =>
              sum +
              (item.product.originalPrice ?? item.product.price) *
                  item.quantity,
        ),
      );

  double get productSavings =>
      _roundCents((totalMrp - subtotal).clamp(0.0, double.infinity));

  double get couponDiscount {
    if (_items.isEmpty || _appliedCoupon == null) return 0.0;
    switch (_appliedCoupon) {
      case 'SAVE10':
        return _roundCents(subtotal * 0.10);
      case 'WELCOME20':
        return subtotal >= 100.0 ? 20.0 : 0.0;
      default:
        return 0.0;
    }
  }

  double get discountedSubtotal =>
      _roundCents((subtotal - couponDiscount).clamp(0.0, double.infinity));

  double get shippingFee {
    if (_items.isEmpty || subtotal >= freeShippingThreshold) {
      return 0.0;
    }
    return standardShippingFee;
  }

  double get total => _roundCents(discountedSubtotal + shippingFee);

  double get totalSavings => _roundCents(productSavings + couponDiscount);

  double get amountUntilFreeShipping {
    final remaining = freeShippingThreshold - subtotal;
    return remaining > 0 ? remaining : 0.0;
  }

  /// Applies a supported promo code (`SAVE10` or single-use `WELCOME20`).
  /// Returns `null` on success, or an error message if invalid/ineligible.
  String? applyCouponWithReason(String code) {
    final normalized = code.trim().toUpperCase();
    if (normalized == 'SAVE10') {
      _appliedCoupon = normalized;
      return null;
    }
    if (normalized == 'WELCOME20') {
      if (_usedCoupons.contains('WELCOME20') || _orders.isNotEmpty) {
        return 'WELCOME20 is valid on your first order only';
      }
      if (subtotal < 100.0) {
        return 'WELCOME20 requires a minimum subtotal of \$100';
      }
      _appliedCoupon = normalized;
      return null;
    }
    return 'Invalid code. Try SAVE10 or WELCOME20';
  }

  /// Applies a supported promo code (`SAVE10` or `WELCOME20`).
  bool applyCoupon(String code) => applyCouponWithReason(code) == null;

  void removeCoupon() {
    _appliedCoupon = null;
  }

  void addItem(Product product, {int quantity = 1, String? variant}) {
    if (quantity <= 0) return;
    final resolvedVariant = variant ??
        (product.variants.isNotEmpty ? product.variants.first : null);
    final key = '${product.id}_${resolvedVariant ?? 'default'}';

    final existingIndex = _items.indexWhere((item) => item.key == key);
    if (existingIndex >= 0) {
      final existing = _items[existingIndex];
      final nextQty = (existing.quantity + quantity).clamp(1, maxQuantityPerItem);
      _items[existingIndex] = existing.copyWith(quantity: nextQty);
    } else {
      _items.add(
        CartItem(
          product: product,
          quantity: quantity.clamp(1, maxQuantityPerItem),
          selectedVariant: resolvedVariant,
        ),
      );
    }
  }

  void updateQuantity(String itemKey, int quantity) {
    final index = _items.indexWhere((item) => item.key == itemKey);
    if (index < 0) return;
    if (quantity <= 0) {
      _items.removeAt(index);
    } else {
      _items[index] = _items[index].copyWith(
        quantity: quantity.clamp(1, maxQuantityPerItem),
      );
    }
    _revalidateCoupon();
  }

  void removeItem(String itemKey) {
    _items.removeWhere((item) => item.key == itemKey);
    _revalidateCoupon();
  }

  void clear() {
    _items.clear();
    _appliedCoupon = null;
  }

  /// Clears user-scoped cart, coupon usage, order sequence, and orders on logout.
  void resetSession() {
    _items.clear();
    _orders.clear();
    _usedCoupons.clear();
    _appliedCoupon = null;
    _orderSequence = 1001;
  }

  void _revalidateCoupon() {
    if (_items.isEmpty) {
      _appliedCoupon = null;
      return;
    }
    if (_appliedCoupon == 'WELCOME20' && subtotal < 100.0) {
      _appliedCoupon = null;
    }
  }

  Order? placeOrder({
    String deliveryAddress = 'Bengaluru, 560001',
    String paymentMethod = 'UPI / Instant Pay',
  }) {
    if (_items.isEmpty) return null;
    final order = Order(
      id: 'ORD-${_orderSequence++}',
      items: List<CartItem>.unmodifiable(_items),
      subtotal: subtotal,
      discount: couponDiscount,
      shipping: shippingFee,
      total: total,
      createdAt: DateTime.now(),
      status: 'Confirmed',
      deliveryAddress: deliveryAddress,
      paymentMethod: paymentMethod,
    );
    if (_appliedCoupon == 'WELCOME20') {
      _usedCoupons.add('WELCOME20');
    }
    _orders.insert(0, order);
    _items.clear();
    _appliedCoupon = null;
    return order;
  }
}
