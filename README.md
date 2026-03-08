# 🛍 Product Catalog App — Flutter

A fully-featured product catalog mobile app built with Flutter, using the [DummyJSON API](https://dummyjson.com/products).

---

## 📸 Features

| Feature | Status |
|---|---|
| Product Listing (Grid) | ✅ |
| Product Detail Screen | ✅ |
| Search with Debounce | ✅ |
| Category Filtering | ✅ |
| Infinite Scroll / Pagination | ✅ |
| Favorites (Persisted) | ✅ |
| Dark / Light Mode | ✅ |
| Skeleton Loading UI | ✅ |
| Pull to Refresh | ✅ |
| Error Handling + Empty States | ✅ |
| Product Sorting (Price / Rating) | ✅ |
| Product Share | ✅ |
| Image Gallery (Detail) | ✅ |

---

## 🏛 Architecture

```
lib/
├── main.dart                  # App entry, theme switching
├── models/
│   └── product.dart           # Product data model
├── services/
│   └── api_service.dart       # All API calls (http)
├── providers/
│   └── favorites_provider.dart # ChangeNotifier + SharedPreferences
├── screens/
│   ├── home_screen.dart       # Catalog grid, categories, sort
│   ├── detail_screen.dart     # Gallery, full details, CTA
│   ├── search_screen.dart     # Debounced search
│   └── favorites_screen.dart  # Saved products
├── widgets/
│   └── widgets.dart           # ProductCard, SkeletonCard, StarRating, EmptyState, SortSheet
└── theme/
    └── app_theme.dart         # Dark + Light ThemeData
```

### Pattern: Provider + Service Layer
- **Provider** (`FavoritesProvider`) — reactive state for favorites, persisted via `SharedPreferences`
- **ApiService** — all network calls in one place, returns typed models
- **Screens** — call services directly for local state (loading/error/data) via `setState`
- **Widgets** — purely presentational, receive data via constructor

---

## 🚀 Setup Instructions

### Prerequisites
- Flutter SDK ≥ 3.0.0
- Dart SDK ≥ 3.0.0
- Android Studio / VS Code with Flutter plugin
- Android emulator or physical device

### Run the App

```bash
# 1. Clone the repo
git clone https://github.com/YOUR_USERNAME/product_catalog.git
cd product_catalog

# 2. Install dependencies
flutter pub get

# 3. Run on emulator or device
flutter run

# 4. Build release APK
flutter build apk --release
# APK location: build/app/outputs/flutter-apk/app-release.apk
```

---

## 📦 Dependencies

| Package | Purpose |
|---|---|
| `provider` | State management |
| `http` | API calls |
| `cached_network_image` | Image loading + caching |
| `shimmer` | Skeleton loading animations |
| `shared_preferences` | Local favorites persistence |
| `share_plus` | Share products |
| `flutter_staggered_grid_view` | Grid layouts |

---

## 🎨 Design Highlights
- **Dark & Light themes** — toggle in the app bar
- **Skeleton shimmer** — shows while content loads
- **Category chips** — horizontal scroll filter bar
- **Image gallery** — swipeable with thumbnail strip and dot indicators
- **Sort bottom sheet** — sort by price or rating
- **Quick search suggestions** — tap to search popular terms
