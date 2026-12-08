import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopping_app/main.dart';

void main() {
  testWidgets('Browse catalog, filter, add to cart, and checkout',
      (WidgetTester tester) async {
    await tester.pumpWidget(const ShoppingApp());

    // Initial catalog renders products.
    expect(find.text('ShopSwift'), findsOneWidget);
    expect(find.text('Studio Wireless Headphones'), findsOneWidget);

    // Search filters the grid.
    await tester.enterText(find.byKey(const Key('search_field')), 'Keyboard');
    await tester.pump();
    expect(find.text('Mechanical Tactile Keyboard'), findsOneWidget);
    expect(find.text('Studio Wireless Headphones'), findsNothing);

    // Clear search.
    await tester.tap(find.byKey(const Key('clear_search_btn')));
    await tester.pump();
    expect(find.text('Studio Wireless Headphones'), findsOneWidget);

    // Quick-add first product to cart.
    final quickAddBtn = find.byKey(const Key('quick_add_p1'));
    await tester.ensureVisible(quickAddBtn);
    await tester.pumpAndSettle();
    await tester.tap(quickAddBtn);
    await tester.pump();

    // Navigate to Cart tab and wait for the quick-add SnackBar to dismiss.
    await tester.tap(find.text('Cart'));
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    expect(find.text('Your Cart'), findsOneWidget);
    expect(find.text('Studio Wireless Headphones'), findsOneWidget);

    // Checkout and confirm dialog.
    await tester.tap(find.byKey(const Key('checkout_btn')));
    await tester.pumpAndSettle();

    expect(find.text('Order Confirmed!'), findsOneWidget);
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    expect(find.text('Your cart is empty'), findsOneWidget);
  });
}
