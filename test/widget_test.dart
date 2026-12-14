import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopping_app/main.dart';

void main() {
  testWidgets(
      'Login with OTP, browse catalog, add to cart, apply coupon, checkout, and check Account location',
      (WidgetTester tester) async {
    await tester.pumpWidget(const ShoppingApp());

    // Flipkart-style login page renders first.
    expect(find.text('Log in for the best experience'), findsOneWidget);

    // Enter phone number, request OTP, and verify.
    await tester.enterText(
      find.byKey(const Key('login_identifier_field')),
      '9876543210',
    );
    await tester.tap(find.byKey(const Key('login_continue_btn')));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('otp_field')), '1234');
    await tester.tap(find.byKey(const Key('verify_otp_btn')));
    await tester.pumpAndSettle();

    // Marketplace home renders after login.
    expect(find.text('ShopSwift'), findsOneWidget);
    expect(find.text('Deals of the Day'), findsOneWidget);

    // Search filters the grid.
    await tester.enterText(find.byKey(const Key('search_field')), 'Keyboard');
    await tester.pump();
    expect(find.text('Mechanical Tactile Keyboard'), findsOneWidget);
    expect(find.text('Studio Wireless Headphones'), findsNothing);

    // Clear search.
    await tester.tap(find.byKey(const Key('clear_search_btn')));
    await tester.pump();
    expect(find.text('Studio Wireless Headphones'), findsWidgets);

    // Scroll down to the product grid and quick-add first product to cart.
    final quickAddBtn = find.byKey(const Key('quick_add_p1'));
    await tester.scrollUntilVisible(
      quickAddBtn,
      250.0,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(quickAddBtn);
    await tester.pump();

    // Navigate to Cart tab.
    await tester.tap(find.text('Cart'));
    await tester.pumpAndSettle();

    expect(find.text('Your Cart'), findsOneWidget);
    expect(find.text('Studio Wireless Headphones'), findsOneWidget);

    // Apply SAVE10 coupon.
    final applyCouponBtn = find.byKey(const Key('apply_coupon_btn'));
    await tester.ensureVisible(applyCouponBtn);
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('coupon_field')), 'SAVE10');
    await tester.tap(applyCouponBtn);
    await tester.pumpAndSettle();
    expect(find.text('Coupon Discount'), findsOneWidget);

    // Open Checkout bottom sheet, enter UPI ID, and place order.
    await tester.tap(find.byKey(const Key('checkout_btn')));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('upi_id_field')), 'sahil@upi');
    await tester.tap(find.byKey(const Key('place_order_btn')));
    await tester.pumpAndSettle();

    expect(find.text('Order Confirmed!'), findsOneWidget);
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    expect(find.text('Your cart is empty'), findsOneWidget);

    // Navigate to Account tab and verify profile + saved addresses.
    await tester.tap(find.text('Account'));
    await tester.pumpAndSettle();

    expect(find.text('My Account'), findsOneWidget);
    expect(find.text('250 SuperCoins'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Saved Addresses & Location'),
      200.0,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Saved Addresses & Location'), findsOneWidget);
  });
}
