import 'cart_item.dart';

/// Immutable domain model representing a completed marketplace order.
class Order {
  const Order({
    required this.id,
    required this.items,
    required this.subtotal,
    required this.discount,
    required this.shipping,
    required this.total,
    required this.createdAt,
    required this.status,
    this.deliveryAddress = 'Bengaluru, 560001',
    this.paymentMethod = 'UPI / Instant Pay',
  });

  final String id;
  final List<CartItem> items;
  final double subtotal;
  final double discount;
  final double shipping;
  final double total;
  final DateTime createdAt;
  final String status;
  final String deliveryAddress;
  final String paymentMethod;

  int get totalItems => items.fold<int>(0, (sum, item) => sum + item.quantity);
}
