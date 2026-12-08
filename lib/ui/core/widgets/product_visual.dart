import 'package:flutter/material.dart';

import '../../../domain/models/product.dart';

/// Displays the product asset image with a graceful gradient-and-icon fallback.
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
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Image.asset(
        product.imageAsset,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            decoration: BoxDecoration(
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
        },
      ),
    );
  }
}
