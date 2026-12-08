import 'package:flutter/material.dart';

/// Immutable domain model representing a product in the marketplace catalog.
class Product {
  const Product({
    required this.id,
    required this.name,
    required this.brand,
    required this.description,
    required this.price,
    required this.category,
    required this.rating,
    required this.reviewCount,
    required this.icon,
    required this.accentColor,
    required this.imageAsset,
    this.originalPrice,
    this.variants = const <String>[],
    this.highlights = const <String>[],
    this.isFeatured = false,
    this.isExpressDelivery = true,
    this.deliveryEstimate = 'Free delivery by Tomorrow',
  });

  final String id;
  final String name;
  final String brand;
  final String description;
  final double price;
  final double? originalPrice;
  final String category;
  final double rating;
  final int reviewCount;
  final IconData icon;
  final Color accentColor;
  final String imageAsset;
  final List<String> variants;
  final List<String> highlights;
  final bool isFeatured;
  final bool isExpressDelivery;
  final String deliveryEstimate;

  bool get hasDiscount => originalPrice != null && originalPrice! > price;

  int get discountPercent {
    if (!hasDiscount) return 0;
    return (((originalPrice! - price) / originalPrice!) * 100).round();
  }

  double get savings => hasDiscount ? (originalPrice! - price) : 0.0;
}
