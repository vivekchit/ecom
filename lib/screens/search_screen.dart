import 'dart:async';
import 'package:flutter/material.dart';
import '../models/product.dart';
import '../services/api_service.dart';
import '../widgets/widgets.dart';
import '../theme/app_theme.dart';
import 'detail_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _api = ApiService();
  final _ctrl = TextEditingController();
  final _focus = FocusNode();
  Timer? _debounce;

  List<Product> _results = [];
  bool _loading = false;
  String? _error;
  bool _searched = false;

  @override
  void initState() {
    super.initState();
    _focus.requestFocus();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _ctrl.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _onChanged(String q) {
    _debounce?.cancel();
    if (q.trim().isEmpty) {
      setState(() { _results = []; _loading = false; _searched = false; _error = null; });
      return;
    }
    setState(() => _loading = true);
    _debounce = Timer(const Duration(milliseconds: 400), () => _search(q));
  }

  Future<void> _search(String q) async {
    if (q.trim().isEmpty) return;
    setState(() { _loading = true; _error = null; });
    try {
      final res = await _api.searchProducts(q.trim());
      setState(() { _results = res; _loading = false; _searched = true; });
    } catch (e) {
      setState(() { _error = 'Search failed. Please try again.'; _loading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _ctrl,
          focusNode: _focus,
          onChanged: _onChanged,
          onSubmitted: _search,
          style: TextStyle(
            color: isDark ? AppTheme.textPrimary : const Color(0xFF0A0A0F),
            fontSize: 16,
          ),
          decoration: InputDecoration(
            hintText: 'Search products...',
            prefixIcon: const Icon(Icons.search_rounded, size: 20),
            suffixIcon: _ctrl.text.isNotEmpty
                ? GestureDetector(
                    onTap: () {
                      _ctrl.clear();
                      setState(() { _results = []; _searched = false; _error = null; });
                    },
                    child: const Icon(Icons.close_rounded, size: 18),
                  )
                : null,
            contentPadding: const EdgeInsets.symmetric(vertical: 10),
            isDense: true,
          ),
        ),
      ),
      body: Builder(builder: (context) {
        if (_loading) {
          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12,
              childAspectRatio: 0.68,
            ),
            itemCount: 4,
            itemBuilder: (_, __) => const SkeletonCard(),
          );
        }

        if (_error != null) {
          return EmptyState(
            icon: '⚠️', title: 'Search Failed',
            subtitle: _error!,
            onRetry: () => _search(_ctrl.text),
          );
        }

        if (!_searched) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('🔍', style: TextStyle(fontSize: 60)),
                const SizedBox(height: 16),
                const Text('Search Products',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800,
                        color: AppTheme.textPrimary)),
                const SizedBox(height: 8),
                const Text('Type a keyword to find products',
                    style: TextStyle(fontSize: 14, color: AppTheme.textSecondary)),
                const SizedBox(height: 24),
                // Quick suggestions
                Wrap(
                  spacing: 8, runSpacing: 8,
                  children: ['phone', 'laptop', 'shoes', 'perfume', 'watch'].map((tag) =>
                    GestureDetector(
                      onTap: () {
                        _ctrl.text = tag;
                        _ctrl.selection = TextSelection.fromPosition(
                            TextPosition(offset: tag.length));
                        _search(tag);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: isDark ? AppTheme.surface : Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppTheme.border),
                        ),
                        child: Text(tag,
                            style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary)),
                      ),
                    ),
                  ).toList(),
                ),
              ],
            ),
          );
        }

        if (_results.isEmpty) {
          return EmptyState(
            icon: '🔍',
            title: 'No Results',
            subtitle: 'No products found for "${_ctrl.text}". Try something else.',
          );
        }

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text('${_results.length} results for "${_ctrl.text}"',
                    style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
              ),
            ),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12,
                  childAspectRatio: 0.68,
                ),
                itemCount: _results.length,
                itemBuilder: (_, i) => ProductCard(
                  product: _results[i],
                  onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => DetailScreen(product: _results[i]))),
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}
