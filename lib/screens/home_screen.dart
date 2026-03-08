import 'package:appdemo/screens/search_screen.dart';
import 'package:flutter/material.dart';
import '../../models/product.dart';
import '../../services/api_service.dart';
import '../../widgets/widgets.dart';
import '../../theme/app_theme.dart';
import 'detail_screen.dart';
import 'favorites_screen.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback onToggleTheme;
  final bool isDark;

  const HomeScreen({super.key, required this.onToggleTheme, required this.isDark});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _api = ApiService();
  final _scrollCtrl = ScrollController();

  List<Product> _products = [];
  List<String> _categories = [];
  String _selectedCategory = 'all';
  bool _loading = true;
  bool _loadingMore = false;
  bool _hasMore = true;
  int _total = 0;
  String? _error;
  SortOption _sort = SortOption.none;
  int _navIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadInitial();
    _scrollCtrl.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadInitial() async {
    setState(() { _loading = true; _error = null; _products = []; _hasMore = true; });
    try {
      final cats = await _api.fetchCategories();
      final res = await _api.fetchProducts(skip: 0);
      setState(() {
        _categories = cats;
        _products = res['products'];
        _total = res['total'];
        _hasMore = _products.length < _total;
        _loading = false;
      });
    } catch (e) {
      setState(() { _error = e.toString(); _loading = false; });
    }
  }

  Future<void> _loadMore() async {
    if (_loadingMore || !_hasMore || _selectedCategory != 'all') return;
    setState(() => _loadingMore = true);
    try {
      final res = await _api.fetchProducts(skip: _products.length);
      setState(() {
        _products.addAll(res['products']);
        _hasMore = _products.length < _total;
        _loadingMore = false;
      });
    } catch (_) {
      setState(() => _loadingMore = false);
    }
  }

  Future<void> _selectCategory(String cat) async {
    if (_selectedCategory == cat) return;
    setState(() { _selectedCategory = cat; _loading = true; _error = null; });
    try {
      if (cat == 'all') {
        final res = await _api.fetchProducts(skip: 0);
        setState(() {
          _products = res['products'];
          _total = res['total'];
          _hasMore = _products.length < _total;
        });
      } else {
        final prods = await _api.fetchByCategory(cat);
        setState(() { _products = prods; _hasMore = false; });
      }
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _loading = false);
    }
  }

  void _onScroll() {
    if (_scrollCtrl.position.pixels >= _scrollCtrl.position.maxScrollExtent - 200) {
      _loadMore();
    }
  }

  List<Product> get _sorted {
    final list = List<Product>.from(_products);
    switch (_sort) {
      case SortOption.priceLow:  list.sort((a, b) => a.price.compareTo(b.price));
      case SortOption.priceHigh: list.sort((a, b) => b.price.compareTo(a.price));
      case SortOption.ratingHigh:list.sort((a, b) => b.rating.compareTo(a.rating));
      case SortOption.ratingLow: list.sort((a, b) => a.rating.compareTo(b.rating));
      default: break;
    }
    return list;
  }

  void _openDetail(Product p) => Navigator.push(context,
    MaterialPageRoute(builder: (_) => DetailScreen(product: p)));

  void _openSearch() => Navigator.push(context,
    MaterialPageRoute(builder: (_) => const SearchScreen()));

  void _openFavorites() => Navigator.push(context,
    MaterialPageRoute(builder: (_) => const FavoritesScreen()));

  void _showSort() => showModalBottomSheet(
    context: context, isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => SortBottomSheet(
      current: _sort,
      onSelected: (s) => setState(() => _sort = s),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Product Catalog'),
        actions: [
          IconButton(
            icon: Icon(_sort != SortOption.none ? Icons.sort_rounded : Icons.sort_rounded,
                color: _sort != SortOption.none ? AppTheme.primary : null),
            tooltip: 'Sort',
            onPressed: _showSort,
          ),
          IconButton(
            icon: Icon(widget.isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded),
            tooltip: 'Toggle theme',
            onPressed: widget.onToggleTheme,
          ),
        ],
      ),
      body: RefreshIndicator(
        color: AppTheme.primary,
        onRefresh: _loadInitial,
        child: CustomScrollView(
          controller: _scrollCtrl,
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            // Category chips──
            SliverToBoxAdapter(
              child: SizedBox(
                height: 44,
                child: _loading && _categories.isEmpty
                    ? const SizedBox()
                    : ListView.builder(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
                        itemCount: _categories.length + 1,
                        itemBuilder: (_, i) {
                          final cat = i == 0 ? 'all' : _categories[i - 1];
                          final label = i == 0 ? '🛍 All' : cat;
                          final selected = _selectedCategory == cat;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(label),
                              selected: selected,
                              onSelected: (_) => _selectCategory(cat),
                            ),
                          );
                        },
                      ),
              ),
            ),

            // Count & Sort Label
            if (!_loading && _error == null)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                  child: Text(
                    '${_products.length} products${_selectedCategory != 'all' ? ' in "$_selectedCategory"' : ''}',
                    style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                  ),
                ),
              ),

            // Grid Content
            if (_loading)
              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverGrid(
                  delegate: SliverChildBuilderDelegate(
                    (_, __) => const SkeletonCard(),
                    childCount: 6,
                  ),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12,
                    childAspectRatio: 0.68,
                  ),
                ),
              )
            else if (_error != null)
              SliverFillRemaining(
                child: EmptyState(
                  icon: '⚠️', title: 'Something went wrong',
                  subtitle: 'Could not load products. Please try again.',
                  onRetry: _loadInitial,
                ),
              )
            else if (_products.isEmpty)
              const SliverFillRemaining(
                child: EmptyState(
                  icon: '📭', title: 'No Products Found',
                  subtitle: 'Try a different category or refresh.',
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                sliver: SliverGrid(
                  delegate: SliverChildBuilderDelegate(
                    (_, i) => ProductCard(
                      product: _sorted[i],
                      onTap: () => _openDetail(_sorted[i]),
                    ),
                    childCount: _sorted.length,
                  ),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12,
                    childAspectRatio: 0.68,
                  ),
                ),
              ),

            // Load More Indicator
            if (_loadingMore)
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
                ),
              ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: AppTheme.border, width: 1)),
        ),
        child: BottomNavigationBar(
          currentIndex: _navIndex,
          onTap: (i) {
            if (i == 1) {
              _openSearch();
            } else if (i == 2) _openFavorites();
            else setState(() => _navIndex = i);
          },
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.storefront_rounded), label: 'Catalog'),
            BottomNavigationBarItem(icon: Icon(Icons.search_rounded), label: 'Search'),
            BottomNavigationBarItem(icon: Icon(Icons.favorite_rounded), label: 'Favorites'),
          ],
        ),
      ),
    );
  }
}
