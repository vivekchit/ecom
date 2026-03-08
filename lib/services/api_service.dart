import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product.dart';

class ApiService {
  static const String _base = 'https://dummyjson.com';
  static const int _limit = 10;

  Future<Map<String, dynamic>> fetchProducts({int skip = 0}) async {
    final res = await http.get(
      Uri.parse('$_base/products?limit=$_limit&skip=$skip'),
    );
    if (res.statusCode == 200) {
      final data = json.decode(res.body);
      return {
        'products': (data['products'] as List)
            .map((e) => Product.fromJson(e))
            .toList(),
        'total': data['total'],
      };
    }
    throw Exception('Failed to load products');
  }

  Future<List<Product>> searchProducts(String query) async {
    final res = await http.get(
      Uri.parse('$_base/products/search?q=$query'),
    );
    if (res.statusCode == 200) {
      final data = json.decode(res.body);
      return (data['products'] as List)
          .map((e) => Product.fromJson(e))
          .toList();
    }
    throw Exception('Failed to search products');
  }

  Future<List<String>> fetchCategories() async {
    final res = await http.get(Uri.parse('$_base/products/categories'));
    if (res.statusCode == 200) {
      final data = json.decode(res.body) as List;
      return data.map((e) => e['slug'].toString()).toList();
    }
    throw Exception('Failed to load categories');
  }

  Future<List<Product>> fetchByCategory(String category) async {
    final res = await http.get(
      Uri.parse('$_base/products/category/$category'),
    );
    if (res.statusCode == 200) {
      final data = json.decode(res.body);
      return (data['products'] as List)
          .map((e) => Product.fromJson(e))
          .toList();
    }
    throw Exception('Failed to load category products');
  }
}
