import '../../domain/models/cart_item.dart';
import '../../domain/models/order.dart';
import '../../domain/models/product.dart';

/// Repository managing shopping cart items and placed order history.
class CartRepository {
  static const double freeShippingThreshold = 150.0;
  static const double standardShippingFee = 9.99;

  final List<CartItem> _items = <CartItem>[];
  final List<Order> _orders = <Order>[];
  int _orderSequence = 1001;

  List<CartItem> get items => List<CartItem>.unmodifiable(_items);
  List<Order> get orders => List<Order>.unmodifiable(_orders);

  int get totalItemCount =>
      _items.fold<int>(0, (sum, item) => sum + item.quantity);

  double get subtotal =>
      _items.fold<double>(0.0, (sum, item) => sum + item.totalPrice);

  double get shippingFee {
    if (_items.isEmpty || subtotal >= freeShippingThreshold) {
      return 0.0;
    }
    return standardShippingFee;
  }

  double get total => subtotal + shippingFee;

  double get amountUntilFreeShipping {
    final remaining = freeShippingThreshold - subtotal;
    return remaining > 0 ? remaining : 0.0;
  }

  void addItem(Product product, {int quantity = 1, String? variant}) {
    if (quantity <= 0) return;
    final resolvedVariant = variant ??
        (product.variants.isNotEmpty ? product.variants.first : null);
    final key = '${product.id}_${resolvedVariant ?? 'default'}';

    final existingIndex = _items.indexWhere((item) => item.key == key);
    if (existingIndex >= 0) {
      final existing = _items[existingIndex];
      _items[existingIndex] = existing.copyWith(
        quantity: existing.quantity + quantity,
      );
    } else {
      _items.add(
        CartItem(
          product: product,
          quantity: quantity,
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
      _items[index] = _items[index].copyWith(quantity: quantity);
    }
  }

  void removeItem(String itemKey) {
    _items.removeWhere((item) => item.key == itemKey);
  }

  void clear() {
    _items.clear();
  }

  Order? placeOrder() {
    if (_items.isEmpty) return null;
    final order = Order(
      id: 'ORD-${_orderSequence++}',
      items: List<CartItem>.unmodifiable(_items),
      subtotal: subtotal,
      shipping: shippingFee,
      total: total,
      createdAt: DateTime.now(),
      status: 'Confirmed',
    );
    _orders.insert(0, order);
    _items.clear();
    return order;
  }
}
