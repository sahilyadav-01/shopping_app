import 'package:flutter/material.dart';

import '../../../../domain/models/cart_item.dart';
import '../../../core/widgets/product_visual.dart';
import '../../profile/view_models/profile_view_model.dart';
import '../view_models/cart_view_model.dart';

/// Flipkart/Amazon-style cart with coupons, price details, and checkout sheet.
class CartView extends StatefulWidget {
  const CartView({
    super.key,
    required this.cartViewModel,
    this.profileViewModel,
  });

  final CartViewModel cartViewModel;
  final ProfileViewModel? profileViewModel;

  @override
  State<CartView> createState() => _CartViewState();
}

class _CartViewState extends State<CartView> {
  final TextEditingController _couponController = TextEditingController();

  @override
  void dispose() {
    _couponController.dispose();
    super.dispose();
  }

  void _applyCoupon() {
    final code = _couponController.text.trim();
    if (code.isEmpty) return;
    final error = widget.cartViewModel.applyCouponWithReason(code);
    if (error != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(error),
            duration: const Duration(seconds: 2),
          ),
        );
    }
  }

  Future<void> _openCheckoutSheet() async {
    if (widget.profileViewModel != null &&
        !widget.profileViewModel!.isLoggedIn) {
      await showDialog<void>(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            title: const Text('Sign in required'),
            content: const Text(
              'Please sign in to proceed to checkout and place your order.',
            ),
            actions: <Widget>[
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () {
                  Navigator.of(dialogContext).pop();
                  widget.profileViewModel!.logout();
                },
                child: const Text('Sign In'),
              ),
            ],
          );
        },
      );
      return;
    }

    final savedAddresses = widget.profileViewModel?.addresses
            .map((a) => a.fullAddress)
            .toList() ??
        const <String>[
          'Home • Bengaluru, 560001',
          'Office • Outer Ring Rd, Bengaluru',
        ];
    final initialAddress =
        widget.profileViewModel?.defaultAddress.fullAddress ??
            savedAddresses.first;

    final result = await showModalBottomSheet<_CheckoutSelection>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => _CheckoutSheet(
        savedAddresses: savedAddresses,
        initialAddress: initialAddress,
        totalAmount: widget.cartViewModel.total,
      ),
    );

    if (result == null || !mounted) return;

    final order = widget.cartViewModel.checkout(
      deliveryAddress: result.address,
      paymentMethod: result.paymentMethod,
    );
    if (order == null) return;
    _couponController.clear();

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          icon: Icon(
            Icons.check_circle_rounded,
            size: 48,
            color: Theme.of(dialogContext).colorScheme.primary,
          ),
          title: const Text('Order Confirmed!'),
          content: Text(
            'Order ${order.id} for \$${order.total.toStringAsFixed(2)} via ${order.paymentMethod} has been placed.',
            textAlign: TextAlign.center,
          ),
          actions: <Widget>[
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Done'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Your Cart',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: <Widget>[
          ListenableBuilder(
            listenable: widget.cartViewModel,
            builder: (context, _) {
              if (widget.cartViewModel.isEmpty) return const SizedBox.shrink();
              return TextButton(
                onPressed: () {
                  _couponController.clear();
                  widget.cartViewModel.clearCart();
                },
                child: const Text('Clear'),
              );
            },
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: widget.cartViewModel,
        builder: (context, _) {
          if (widget.cartViewModel.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(
                    Icons.shopping_cart_outlined,
                    size: 64,
                    color: theme.colorScheme.outline,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Your cart is empty',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Browse deals and add items to your cart.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            );
          }

          final progress = (widget.cartViewModel.subtotal /
                  widget.cartViewModel.freeShippingThreshold)
              .clamp(0.0, 1.0);

          return Column(
            children: <Widget>[
              Container(
                margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primaryContainer.withAlpha(110),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      widget.cartViewModel.amountUntilFreeShipping == 0
                          ? 'Your order qualifies for FREE Express Delivery!'
                          : 'Add \$${widget.cartViewModel.amountUntilFreeShipping.toStringAsFixed(2)} more for free delivery',
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(value: progress),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: <Widget>[
                    ...widget.cartViewModel.items.map(
                      (item) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _CartItemTile(
                          item: item,
                          maxQuantity: widget.cartViewModel.maxQuantityPerItem,
                          onIncrement: () =>
                              widget.cartViewModel.incrementQuantity(item),
                          onDecrement: () {
                            widget.cartViewModel.decrementQuantity(item);
                            if (widget.cartViewModel.appliedCoupon == null) {
                              _couponController.clear();
                            }
                          },
                          onRemove: () {
                            widget.cartViewModel.removeItem(item);
                            if (widget.cartViewModel.appliedCoupon == null) {
                              _couponController.clear();
                            }
                          },
                        ),
                      ),
                    ),

                    // Apply Coupon Card
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            const Text(
                              'Apply Promo Coupon',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: <Widget>[
                                Expanded(
                                  child: TextField(
                                    key: const Key('coupon_field'),
                                    controller: _couponController,
                                    textCapitalization:
                                        TextCapitalization.characters,
                                    decoration: const InputDecoration(
                                      hintText: 'SAVE10 or WELCOME20',
                                      isDense: true,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                FilledButton.tonal(
                                  key: const Key('apply_coupon_btn'),
                                  onPressed: _applyCoupon,
                                  child: const Text('Apply'),
                                ),
                              ],
                            ),
                            if (widget.cartViewModel.appliedCoupon != null)
                              Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Row(
                                  children: <Widget>[
                                    const Icon(
                                      Icons.check_circle_rounded,
                                      size: 16,
                                      color: Color(0xFF16A34A),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      '${widget.cartViewModel.appliedCoupon} applied (-\$$couponFormatted)',
                                      style: const TextStyle(
                                        color: Color(0xFF16A34A),
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const Spacer(),
                                    TextButton(
                                      onPressed: () {
                                        _couponController.clear();
                                        widget.cartViewModel.removeCoupon();
                                      },
                                      child: const Text('Remove'),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  border: Border(
                    top: BorderSide(color: theme.colorScheme.outlineVariant),
                  ),
                ),
                child: SafeArea(
                  top: false,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      _SummaryRow(
                        label:
                            'Price (${widget.cartViewModel.totalItemCount} ${widget.cartViewModel.totalItemCount == 1 ? 'item' : 'items'})',
                        value:
                            '\$${widget.cartViewModel.totalMrp.toStringAsFixed(2)}',
                      ),
                      if (widget.cartViewModel.productSavings > 0) ...<Widget>[
                        const SizedBox(height: 6),
                        _SummaryRow(
                          label: 'Discount on MRP',
                          value:
                              '-\$${widget.cartViewModel.productSavings.toStringAsFixed(2)}',
                          valueColor: const Color(0xFF16A34A),
                        ),
                      ],
                      if (widget.cartViewModel.couponDiscount > 0) ...<Widget>[
                        const SizedBox(height: 6),
                        _SummaryRow(
                          label: 'Coupon Discount',
                          value:
                              '-\$${widget.cartViewModel.couponDiscount.toStringAsFixed(2)}',
                          valueColor: const Color(0xFF16A34A),
                        ),
                      ],
                      const SizedBox(height: 6),
                      _SummaryRow(
                        label: 'Delivery Charges',
                        value: widget.cartViewModel.shippingFee == 0
                            ? 'FREE'
                            : '\$${widget.cartViewModel.shippingFee.toStringAsFixed(2)}',
                        valueColor: widget.cartViewModel.shippingFee == 0
                            ? const Color(0xFF16A34A)
                            : null,
                      ),
                      const Divider(height: 20),
                      _SummaryRow(
                        label: 'Total Amount',
                        value:
                            '\$${widget.cartViewModel.total.toStringAsFixed(2)}',
                        isBold: true,
                      ),
                      if (widget.cartViewModel.totalSavings > 0) ...<Widget>[
                        const SizedBox(height: 6),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'You will save \$${widget.cartViewModel.totalSavings.toStringAsFixed(2)} on this order',
                            style: const TextStyle(
                              color: Color(0xFF16A34A),
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          key: const Key('checkout_btn'),
                          onPressed: _openCheckoutSheet,
                          child: const Text('Proceed to Checkout'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  String get couponFormatted =>
      widget.cartViewModel.couponDiscount.toStringAsFixed(2);
}

class _CartItemTile extends StatelessWidget {
  const _CartItemTile({
    required this.item,
    required this.maxQuantity,
    required this.onIncrement,
    required this.onDecrement,
    required this.onRemove,
  });

  final CartItem item;
  final int maxQuantity;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Dismissible(
      key: Key('cart_dismiss_${item.key}'),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onRemove(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: theme.colorScheme.error,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Icon(
          Icons.delete_outline_rounded,
          color: theme.colorScheme.onError,
        ),
      ),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: <Widget>[
              SizedBox(
                width: 72,
                height: 72,
                child: ProductVisual(product: item.product, iconSize: 32),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      item.product.brand,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      item.product.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (item.selectedVariant != null) ...<Widget>[
                      const SizedBox(height: 2),
                      Text(
                        item.selectedVariant!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                    const SizedBox(height: 6),
                    Text(
                      '\$${item.totalPrice.toStringAsFixed(2)}',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  IconButton(
                    key: Key('dec_${item.product.id}'),
                    onPressed: onDecrement,
                    icon: const Icon(Icons.remove_circle_outline_rounded),
                  ),
                  Text(
                    '${item.quantity}',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    key: Key('inc_${item.product.id}'),
                    onPressed: item.quantity < maxQuantity ? onIncrement : null,
                    icon: const Icon(Icons.add_circle_outline_rounded),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.isBold = false,
    this.valueColor,
  });

  final String label;
  final String value;
  final bool isBold;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final baseStyle = isBold
        ? Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            )
        : Theme.of(context).textTheme.bodyMedium;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        Text(label, style: baseStyle),
        Text(
          value,
          style: baseStyle?.copyWith(color: valueColor),
        ),
      ],
    );
  }
}

class _CheckoutSelection {
  const _CheckoutSelection({
    required this.address,
    required this.paymentMethod,
  });

  final String address;
  final String paymentMethod;
}

class _CheckoutSheet extends StatefulWidget {
  const _CheckoutSheet({
    required this.savedAddresses,
    required this.initialAddress,
    required this.totalAmount,
  });

  final List<String> savedAddresses;
  final String initialAddress;
  final double totalAmount;

  @override
  State<_CheckoutSheet> createState() => _CheckoutSheetState();
}

class _CheckoutSheetState extends State<_CheckoutSheet> {
  static const List<String> _paymentOptions = <String>[
    'UPI / Instant Pay',
    'Credit / Debit Card',
    'Cash on Delivery',
  ];

  late String _selectedAddress;
  String _selectedPayment = _paymentOptions.first;
  final TextEditingController _upiController = TextEditingController();
  final TextEditingController _cardController = TextEditingController();
  final TextEditingController _expiryController = TextEditingController();
  final TextEditingController _cvvController = TextEditingController();
  String? _paymentError;

  @override
  void initState() {
    super.initState();
    _selectedAddress = widget.initialAddress;
  }

  @override
  void dispose() {
    _upiController.dispose();
    _cardController.dispose();
    _expiryController.dispose();
    _cvvController.dispose();
    super.dispose();
  }

  static bool _isValidLuhn(String digits) {
    if (digits.length < 13 || digits.length > 19) return false;
    var sum = 0;
    var alternate = false;
    for (var i = digits.length - 1; i >= 0; i--) {
      var n = int.parse(digits[i]);
      if (alternate) {
        n *= 2;
        if (n > 9) n -= 9;
      }
      sum += n;
      alternate = !alternate;
    }
    return sum % 10 == 0;
  }

  static bool _isValidExpiry(String input) {
    final match = RegExp(r'^(\d{2})/(\d{2})$').firstMatch(input.trim());
    if (match == null) return false;
    final month = int.parse(match.group(1)!);
    final year = 2000 + int.parse(match.group(2)!);
    if (month < 1 || month > 12) return false;
    final now = DateTime.now();
    return year > now.year || (year == now.year && month >= now.month);
  }

  void _submit() {
    if (_selectedPayment == 'UPI / Instant Pay') {
      final upi = _upiController.text.trim();
      if (!RegExp(r'^[\w.\-]+@[\w.\-]+$').hasMatch(upi)) {
        setState(
          () => _paymentError = 'Enter a valid UPI ID (e.g. sahil@upi)',
        );
        return;
      }
    } else if (_selectedPayment == 'Credit / Debit Card') {
      final digits = _cardController.text.replaceAll(RegExp(r'\D'), '');
      if (!_isValidLuhn(digits)) {
        setState(
          () => _paymentError = 'Enter a valid card number',
        );
        return;
      }
      if (!_isValidExpiry(_expiryController.text)) {
        setState(
          () => _paymentError = 'Enter a valid future expiry (MM/YY)',
        );
        return;
      }
      final cvv = _cvvController.text.trim();
      if (!RegExp(r'^\d{3,4}$').hasMatch(cvv)) {
        setState(
          () => _paymentError = 'Enter a valid 3 or 4 digit CVV',
        );
        return;
      }
    }
    Navigator.of(context).pop(
      _CheckoutSelection(
        address: _selectedAddress,
        paymentMethod: _selectedPayment,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          20,
          4,
          20,
          MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Text(
              'Checkout',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 14),
            const Text(
              'Delivery Address',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            ...widget.savedAddresses.map((addr) {
              final selected = addr == _selectedAddress;
              return ListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                leading: Icon(
                  selected
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_off_rounded,
                  color: selected ? theme.colorScheme.primary : null,
                ),
                title: Text(addr),
                onTap: () => setState(() => _selectedAddress = addr),
              );
            }),
            const SizedBox(height: 10),
            const Text(
              'Payment Method',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            ..._paymentOptions.map((method) {
              final selected = method == _selectedPayment;
              return ListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                leading: Icon(
                  selected
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_off_rounded,
                  color: selected ? theme.colorScheme.primary : null,
                ),
                title: Text(method),
                onTap: () => setState(() {
                  _selectedPayment = method;
                  _paymentError = null;
                }),
              );
            }),
            if (_selectedPayment == 'UPI / Instant Pay') ...<Widget>[
              const SizedBox(height: 8),
              TextField(
                key: const Key('upi_id_field'),
                controller: _upiController,
                decoration: InputDecoration(
                  labelText: 'UPI ID (e.g. name@upi)',
                  isDense: true,
                  errorText: _paymentError,
                ),
              ),
            ] else if (_selectedPayment == 'Credit / Debit Card') ...<Widget>[
              const SizedBox(height: 8),
              TextField(
                key: const Key('card_number_field'),
                controller: _cardController,
                keyboardType: TextInputType.number,
                maxLength: 19,
                decoration: InputDecoration(
                  labelText: 'Card Number',
                  isDense: true,
                  counterText: '',
                  errorText: _paymentError,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: <Widget>[
                  Expanded(
                    child: TextField(
                      key: const Key('card_expiry_field'),
                      controller: _expiryController,
                      keyboardType: TextInputType.datetime,
                      maxLength: 5,
                      decoration: const InputDecoration(
                        labelText: 'Expiry (MM/YY)',
                        isDense: true,
                        counterText: '',
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      key: const Key('card_cvv_field'),
                      controller: _cvvController,
                      keyboardType: TextInputType.number,
                      obscureText: true,
                      maxLength: 4,
                      decoration: const InputDecoration(
                        labelText: 'CVV',
                        isDense: true,
                        counterText: '',
                      ),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                key: const Key('place_order_btn'),
                onPressed: _submit,
                child: Text(
                  'Place Order • \$${widget.totalAmount.toStringAsFixed(2)}',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
