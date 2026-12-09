# ShopSwift — Flutter Marketplace App

A Flipkart / Amazon-inspired Material 3 Flutter shopping application for **Android** and **iOS**, built with a layered MVVM architecture (`domain`, `data`, `ui`) and zero third-party package dependencies.

## Features
- **Marketplace Home**:
  - `ShopSwift PLUS` header with an interactive **"Deliver to ..."** location picker
  - Real-time search across products, brands, and categories
  - Quick category icon strip (`All`, `Accessories`, `Electronics`, `Fashion`, `Footwear`, `Home`)
  - Swipeable promo banner carousel and **Deals of the Day** horizontal rail
  - Sort sheet (`Relevance`, `Price: Low to High`, `Price: High to Low`, `Top Rated`)
  - Responsive product grid (`SliverLayoutBuilder`) with studio product images (`assets/images/products/`), discount badges, green rating pills, delivery estimates, wishlist toggle, and quick-add
- **Product Details**:
  - Hero product image, brand tag, ratings, MRP vs. deal price, and savings summary
  - Delivery & offers card, variant/size chips, quantity selector, and product highlights
  - Sticky dual-CTA bottom bar (**Add to Cart** and **Buy Now**)
- **Shopping Cart & Checkout**:
  - Free Express Delivery progress bar (\$150 threshold)
  - Quantity +/- controls and swipe-to-dismiss removal
  - Promo coupon support (`SAVE10` for 10% off, `WELCOME20` for \$20 off on orders \$100+)
  - Itemized Price Details with total savings summary
  - Checkout bottom sheet with delivery address and payment method selection (`UPI / Instant Pay`, `Credit / Debit Card`, `Cash on Delivery`)
- **Favorites & Orders**:
  - Wishlist management with quick add-to-cart
  - Order history showing order ID, status, delivery address, and payment method

## Project Structure

```text
lib/
├── data/
│   ├── repositories/   # ProductRepository, CartRepository
│   └── services/       # CatalogService (8 seeded products + asset paths)
├── domain/
│   └── models/         # Product, CartItem, Order
└── ui/
    ├── core/           # AppTheme, ProductVisual
    └── features/       # home, product_detail, cart, favorites, orders
```

## Getting Started

1. Fetch dependencies and run tests:
   ```bash
   flutter pub get
   flutter test
   ```
2. Run on Android or iOS:
   ```bash
   flutter run -d android
   flutter run -d ios      # Requires macOS + Xcode
   ```
3. *(Optional)* If you are running on an Android emulator with limited `/data` storage, build a split-per-ABI debug APK to reduce install size:
   ```bash
   flutter build apk --debug --split-per-abi
   ```
   *(If setting up iOS from scratch on macOS, run `flutter create --platforms=ios .` first to generate `Runner.xcodeproj`.)*

## Author
- **Sahil Yadav** — [GitHub](https://github.com/sahilyadav-01)

## Terms & Policy
- **Terms of Use**: This application is a demo e-commerce / marketplace project built for educational and portfolio purposes. All product listings, prices, promo codes (`SAVE10`, `WELCOME20`), and checkout/payment flows are simulated and do not process real transactions.
- **Privacy Policy**: ShopSwift runs completely offline with local in-memory state. No personal information, delivery addresses, payment details, or analytics are collected, stored externally, or shared with third parties.
- **License**: Provided as-is for learning and development use.
