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
  });
}
