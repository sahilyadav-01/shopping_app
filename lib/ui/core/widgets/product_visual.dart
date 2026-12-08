import 'package:flutter/material.dart';

import '../../../domain/models/product.dart';

/// Stylized product visual card that renders offline without external assets.
class ProductVisual extends StatelessWidget {
  const ProductVisual({
    super.key,
    required this.product,
    this.iconSize = 48,
    this.borderRadius = 14,
  });

  final Product product;
  final double iconSize;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            product.accentColor.withAlpha(38),
            product.accentColor.withAlpha(90),
          ],
        ),
      ),
      child: Center(
        child: Icon(
          product.icon,
          size: iconSize,
          color: product.accentColor,
        ),
      ),
    );
  }
}
