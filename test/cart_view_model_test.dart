import 'package:flutter_test/flutter_test.dart';
import 'package:shopping_app/data/repositories/cart_repository.dart';
import 'package:shopping_app/data/services/catalog_service.dart';
import 'package:shopping_app/ui/features/cart/view_models/cart_view_model.dart';

void main() {
  group('CartViewModel', () {
    late CartViewModel viewModel;
    final products = const CatalogService().fetchProducts();

    setUp(() {
      viewModel = CartViewModel(cartRepository: CartRepository());
    });

    test('starts empty with zero totals', () {
      expect(viewModel.isEmpty, isTrue);
      expect(viewModel.totalItemCount, 0);
      expect(viewModel.subtotal, 0.0);
      expect(viewModel.shippingFee, 0.0);
      expect(viewModel.total, 0.0);
    });

    test('adds items and calculates shipping threshold', () {
      final lamp = products.firstWhere((p) => p.id == 'p6'); // $74.99
      viewModel.addToCart(lamp);

      expect(viewModel.totalItemCount, 1);
      expect(viewModel.subtotal, closeTo(74.99, 0.01));
      expect(viewModel.shippingFee, CartRepository.standardShippingFee);

      viewModel.incrementQuantity(viewModel.items.first);
      viewModel.incrementQuantity(viewModel.items.first);

      expect(viewModel.totalItemCount, 3);
      expect(viewModel.subtotal, greaterThanOrEqualTo(150.0));
      expect(viewModel.shippingFee, 0.0);
    });

    test('checkout creates an order and clears the cart', () {
      final headphones = products.firstWhere((p) => p.id == 'p1');
      viewModel.addToCart(headphones, quantity: 1);

      final order = viewModel.checkout();
      expect(order, isNotNull);
      expect(order!.totalItems, 1);
      expect(viewModel.isEmpty, isTrue);
      expect(viewModel.orders.length, 1);
    });

    test('caps quantity per item at maxQuantityPerItem', () {
      final lamp = products.firstWhere((p) => p.id == 'p6');
      viewModel.addToCart(lamp, quantity: 25);
      expect(viewModel.totalItemCount, CartRepository.maxQuantityPerItem);
    });

    test('WELCOME20 requires \$100+, auto-removes below \$100, and is single-use', () {
      final lamp = products.firstWhere((p) => p.id == 'p6'); // $74.99
      viewModel.addToCart(lamp, quantity: 1);
      expect(viewModel.applyCouponWithReason('WELCOME20'), isNotNull);

      viewModel.incrementQuantity(viewModel.items.first); // $149.98
      expect(viewModel.applyCouponWithReason('WELCOME20'), isNull);
      expect(viewModel.appliedCoupon, 'WELCOME20');

      // Dropping below $100 auto-removes WELCOME20.
      viewModel.decrementQuantity(viewModel.items.first);
      expect(viewModel.appliedCoupon, isNull);

      // Applying again at >= $100 and checking out marks it used.
      viewModel.incrementQuantity(viewModel.items.first);
      expect(viewModel.applyCoupon('WELCOME20'), isTrue);
      viewModel.checkout();

      viewModel.addToCart(lamp, quantity: 2);
      expect(viewModel.applyCoupon('WELCOME20'), isFalse);
    });

    test('resetSession clears cart, orders, and coupon history', () {
      final headphones = products.firstWhere((p) => p.id == 'p1');
      viewModel.addToCart(headphones, quantity: 1);
      viewModel.applyCoupon('WELCOME20');
      viewModel.checkout();
      expect(viewModel.orders.length, 1);

      viewModel.resetSession();
      expect(viewModel.isEmpty, isTrue);
      expect(viewModel.orders, isEmpty);
      expect(viewModel.appliedCoupon, isNull);
    });
  });
}
