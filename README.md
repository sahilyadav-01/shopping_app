# ShopSwift (Flutter Shopping App)

A Material 3 Flutter shopping application for **Android** and **iOS**, built with a layered MVVM architecture (`domain`, `data`, `ui`).

## Features
- **Catalog & Search**: Browse products in a responsive grid (`SliverLayoutBuilder`), filter by category chips, and search in real time.
- **Product Details**: View descriptions, ratings, discount badges, variant/size selection, and quantity controls.
- **Shopping Cart**: Live cart badge, free-shipping threshold progress bar, quantity +/- controls, swipe-to-dismiss, and checkout confirmation.
- **Favorites & Orders**: Save wishlist items and view placed orders.

## Getting Started (Android & iOS)

1. Generate the remaining platform wrapper files (`gradle-wrapper.jar`, `Runner.xcodeproj`, launcher icons) using the Flutter CLI:
   ```bash
   flutter create --platforms=android,ios .
   ```
2. Fetch dependencies and run tests:
   ```bash
   flutter pub get
   flutter test
   ```
3. Run on Android or iOS:
   ```bash
   flutter run -d android
   flutter run -d ios
   ```
