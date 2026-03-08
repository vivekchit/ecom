import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../models/product.dart';

class FavoritesProvider extends ChangeNotifier {
  final List<Product> _favorites = [];
  static const _key = 'favorites';

  List<Product> get favorites => List.unmodifiable(_favorites);

  FavoritesProvider() {
    _load();
  }

  bool isFavorite(int id) => _favorites.any((p) => p.id == id);

  void toggle(Product product) {
    if (isFavorite(product.id)) {
      _favorites.removeWhere((p) => p.id == product.id);
    } else {
      _favorites.add(product);
    }
    notifyListeners();
    _save();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getStringList(_key) ?? [];
    _favorites.clear();
    for (final s in data) {
      try {
        _favorites.add(Product.fromJson(json.decode(s)));
      } catch (_) {}
    }
    notifyListeners();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    // We store minimal info; for full persistence store as JSON
    final data = _favorites
        .map((p) => json.encode({
              'id': p.id,
              'title': p.title,
              'description': p.description,
              'price': p.price,
              'discountPercentage': p.discountPercentage,
              'rating': p.rating,
              'stock': p.stock,
              'brand': p.brand,
              'category': p.category,
              'thumbnail': p.thumbnail,
              'images': p.images,
            }))
        .toList();
    await prefs.setStringList(_key, data);
  }
}
