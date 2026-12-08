import 'package:flutter/material.dart';

import '../../domain/models/product.dart';

/// Stateless service providing the product catalog data.
class CatalogService {
  const CatalogService();

  List<Product> fetchProducts() {
    return const <Product>[
      Product(
        id: 'p1',
        name: 'Studio Wireless Headphones',
        description:
            'Active noise cancellation, 40-hour battery life, and spatial audio with memory foam ear cushions for all-day listening.',
        price: 179.99,
        originalPrice: 229.99,
        category: 'Electronics',
        rating: 4.8,
        reviewCount: 412,
        icon: Icons.headphones_rounded,
        accentColor: Color(0xFF3949AB),
        imageAsset: 'assets/images/products/headphones.jpg',
        variants: <String>['Matte Black', 'Silver', 'Midnight Blue'],
        isFeatured: true,
      ),
      Product(
        id: 'p2',
        name: 'AeroRunner Knit Sneakers',
        description:
            'Breathable engineered mesh upper paired with a dual-density responsive foam midsole built for daily miles.',
        price: 118.00,
        originalPrice: 145.00,
        category: 'Footwear',
        rating: 4.7,
        reviewCount: 289,
        icon: Icons.directions_run_rounded,
        accentColor: Color(0xFFE65100),
        imageAsset: 'assets/images/products/sneakers.jpg',
        variants: <String>['US 8', 'US 9', 'US 10', 'US 11'],
        isFeatured: true,
      ),
      Product(
        id: 'p3',
        name: 'Chrono Minimalist Watch',
        description:
            'Brushed stainless steel case, sapphire crystal glass, and vegetable-tanned Italian leather strap. Water resistant to 50m.',
        price: 149.50,
        category: 'Accessories',
        rating: 4.9,
        reviewCount: 176,
        icon: Icons.watch_rounded,
        accentColor: Color(0xFF00695C),
        imageAsset: 'assets/images/products/watch.jpg',
        variants: <String>['40mm Tan', '40mm Black', '42mm Slate'],
      ),
      Product(
        id: 'p4',
        name: 'Merino Wool Crewneck',
        description:
            'Fine-gauge 100% Australian merino wool sweater. Naturally thermoregulating, soft against the skin, and machine washable.',
        price: 89.00,
        originalPrice: 110.00,
        category: 'Fashion',
        rating: 4.6,
        reviewCount: 134,
        icon: Icons.checkroom_rounded,
        accentColor: Color(0xFF6A1B9A),
        imageAsset: 'assets/images/products/sweater.jpg',
        variants: <String>['S', 'M', 'L', 'XL'],
      ),
      Product(
        id: 'p5',
        name: 'Nordic Ceramic Pour-Over Set',
        description:
            'Hand-glazed stoneware dripper and matching carafe designed for even extraction and rich, clean filter coffee.',
        price: 54.00,
        category: 'Home',
        rating: 4.8,
        reviewCount: 98,
        icon: Icons.coffee_maker_rounded,
        accentColor: Color(0xFF4E342E),
        imageAsset: 'assets/images/products/pourover.jpg',
        variants: <String>['Sandstone', 'Charcoal'],
      ),
      Product(
        id: 'p6',
        name: 'Smart Desk Lamp Pro',
        description:
            'Stepless dimming and color temperature control (2700K–6500K) with an integrated Qi2 wireless charging pad in the base.',
        price: 74.99,
        originalPrice: 89.99,
        category: 'Home',
        rating: 4.5,
        reviewCount: 215,
        icon: Icons.light_rounded,
        accentColor: Color(0xFF0277BD),
        imageAsset: 'assets/images/products/desklamp.jpg',
        variants: <String>['Aluminum', 'Space Gray'],
      ),
      Product(
        id: 'p7',
        name: 'Canvas Weekender Duffel',
        description:
            'Heavyweight waxed canvas with full-grain leather handles, padded 16-inch laptop sleeve, and cabin-approved dimensions.',
        price: 135.00,
        category: 'Accessories',
        rating: 4.7,
        reviewCount: 162,
        icon: Icons.luggage_rounded,
        accentColor: Color(0xFF2E7D32),
        imageAsset: 'assets/images/products/duffel.jpg',
        variants: <String>['Olive', 'Navy', 'Sand'],
      ),
      Product(
        id: 'p8',
        name: 'Mechanical Tactile Keyboard',
        description:
            'Hot-swappable 75% aluminum mechanical keyboard with PBT keycaps, gasket mount, and tri-mode Bluetooth/USB-C connectivity.',
        price: 159.00,
        category: 'Electronics',
        rating: 4.9,
        reviewCount: 340,
        icon: Icons.keyboard_rounded,
        accentColor: Color(0xFF283593),
        imageAsset: 'assets/images/products/keyboard.jpg',
        variants: <String>['Tactile Brown', 'Linear Red'],
      ),
    ];
  }
}
