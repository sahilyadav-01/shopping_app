import 'product.dart';

/// Immutable domain model representing a line item in the shopping cart.
class CartItem {
  const CartItem({
    required this.product,
    required this.quantity,
    this.selectedVariant,
  });

  final Product product;
  final int quantity;
  final String? selectedVariant;

  double get totalPrice => product.price * quantity;

  String get key => '${product.id}_${selectedVariant ?? 'default'}';

  CartItem copyWith({
    Product? product,
    int? quantity,
    String? selectedVariant,
  }) {
    return CartItem(
      product: product ?? this.product,
      quantity: quantity ?? this.quantity,
      selectedVariant: selectedVariant ?? this.selectedVariant,
    );
  }
}
