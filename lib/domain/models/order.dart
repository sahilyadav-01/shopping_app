import 'cart_item.dart';

/// Immutable domain model representing a completed order.
class Order {
  const Order({
    required this.id,
    required this.items,
    required this.subtotal,
    required this.shipping,
    required this.total,
    required this.createdAt,
    required this.status,
  });

  final String id;
  final List<CartItem> items;
  final double subtotal;
  final double shipping;
  final double total;
  final DateTime createdAt;
  final String status;

  int get totalItems => items.fold<int>(0, (sum, item) => sum + item.quantity);
}
