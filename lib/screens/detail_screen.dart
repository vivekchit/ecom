import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../models/product.dart';
import '../../providers/favorites_provider.dart';
import '../../widgets/widgets.dart';
import '../../theme/app_theme.dart';

class DetailScreen extends StatefulWidget {
  final Product product;
  const DetailScreen({super.key, required this.product});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  int _imgIndex = 0;
  late PageController _pageCtrl;

  @override
  void initState() {
    super.initState();
    _pageCtrl = PageController();
  }

  @override
  void dispose() {
    _pageCtrl.dispose();
    super.dispose();
  }

  void _share() {
    Share.share(
      '🛍 ${widget.product.title}\n'
          '💰 \$${widget.product.price}\n'
          '⭐ ${widget.product.rating}/5\n'
          '📦 Brand: ${widget.product.brand}\n'
          '\nCheck it out on Product Catalog!',
    );
  }

  // ─── Helpers ───

  bool _isTablet(BuildContext context) =>
      MediaQuery.of(context).size.shortestSide >= 600;

  bool _isLandscape(BuildContext context) =>
      MediaQuery.of(context).orientation == Orientation.landscape;

  double _galleryHeight(BuildContext context) {
    final size = MediaQuery.of(context).size;
    if (_isTablet(context) && _isLandscape(context)) return size.height * 0.85;
    if (_isTablet(context)) return size.height * 0.45;
    if (_isLandscape(context)) return size.height * 0.75;
    return 320;
  }

  Widget _infoRow(String label, String value, {Color? valueColor}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isTablet = _isTablet(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: TextStyle(
                fontSize: isTablet ? 15 : 13,
                color: AppTheme.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: TextStyle(
                fontSize: isTablet ? 16 : 14,
                color: valueColor ??
                    (isDark ? AppTheme.textPrimary : const Color(0xFF0A0A0F)),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Image Gallery ─────────────────────────────────────────────────────────

  Widget _buildGallery(List<String> images, bool isDark) {
    return Stack(
      children: [
        // Main PageView
        PageView.builder(
          controller: _pageCtrl,
          itemCount: images.length,
          onPageChanged: (i) => setState(() => _imgIndex = i),
          itemBuilder: (_, i) => CachedNetworkImage(
            imageUrl: images[i],
            fit: BoxFit.cover,
            placeholder: (_, __) => Container(color: AppTheme.surface),
            errorWidget: (_, __, ___) => Container(
              color: AppTheme.surface,
              child: const Icon(Icons.image_not_supported_outlined,
                  color: AppTheme.textMuted, size: 60),
            ),
          ),
        ),

        // Dot indicators
        if (images.length > 1)
          Positioned(
            bottom: 12, left: 0, right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                images.length,
                    (i) => AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: _imgIndex == i ? 20 : 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: _imgIndex == i ? AppTheme.primary : Colors.white54,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
            ),
          ),

        // Thumbnail strip
        if (images.length > 1)
          Positioned(
            bottom: 34, left: 0, right: 0,
            child: SizedBox(
              height: _isTablet(context) ? 68 : 56,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: images.length,
                itemBuilder: (_, i) => GestureDetector(
                  onTap: () => _pageCtrl.animateToPage(i,
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.only(right: 8),
                    width: _isTablet(context) ? 60 : 48,
                    height: _isTablet(context) ? 60 : 48,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: _imgIndex == i
                            ? AppTheme.primary
                            : Colors.transparent,
                        width: 2,
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: CachedNetworkImage(
                        imageUrl: images[i],
                        fit: BoxFit.cover,
                        placeholder: (_, __) =>
                            Container(color: AppTheme.surface),
                        errorWidget: (_, __, ___) =>
                            Container(color: AppTheme.surface),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  // ─── Detail Content

  Widget _buildContent(Product p, bool isDark, bool isFav, FavoritesProvider fav) {
    final isTablet = _isTablet(context);
    final hPad = isTablet ? 28.0 : 20.0;

    return Padding(
      padding: EdgeInsets.fromLTRB(hPad, 20, hPad, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Category tag
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppTheme.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppTheme.border),
            ),
            child: Text(
              p.category.toUpperCase(),
              style: TextStyle(
                fontSize: isTablet ? 11 : 10,
                color: AppTheme.primaryLight,
                fontWeight: FontWeight.w700,
                letterSpacing: 1,
              ),
            ),
          ),
          const SizedBox(height: 10),

          // Title
          Text(
            p.title,
            style: TextStyle(
              fontSize: isTablet ? 28 : 22,
              fontWeight: FontWeight.w800,
              color: isDark ? AppTheme.textPrimary : const Color(0xFF0A0A0F),
              height: 1.25,
            ),
          ),
          const SizedBox(height: 10),

          // Rating + Stock
          Row(
            children: [
              StarRating(rating: p.rating, size: isTablet ? 20 : 16),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: p.inStock
                      ? AppTheme.green.withOpacity(0.15)
                      : AppTheme.red.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  p.inStock ? '✓ In Stock (${p.stock})' : '✗ Out of Stock',
                  style: TextStyle(
                    fontSize: isTablet ? 13 : 11,
                    color: p.inStock ? AppTheme.green : AppTheme.red,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Price Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? AppTheme.surface : const Color(0xFFF0F0FF),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.border),
            ),
            child: Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Price',
                        style: TextStyle(
                            fontSize: isTablet ? 14 : 12,
                            color: AppTheme.textSecondary)),
                    const SizedBox(height: 2),
                    Text(
                      '\$${p.price.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontSize: isTablet ? 34 : 28,
                        fontWeight: FontWeight.w900,
                        color: AppTheme.primary,
                      ),
                    ),
                  ],
                ),
                if (p.discountPercentage > 0) ...[
                  const Spacer(),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppTheme.red.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '${p.discountPercentage.toStringAsFixed(1)}% OFF',
                          style: TextStyle(
                            color: AppTheme.red,
                            fontSize: isTablet ? 13 : 11,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'MRP \$${(p.price / (1 - p.discountPercentage / 100)).toStringAsFixed(0)}',
                        style: TextStyle(
                          fontSize: isTablet ? 14 : 12,
                          color: AppTheme.textMuted,
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Description
          Text('Description',
              style: TextStyle(
                fontSize: isTablet ? 20 : 16,
                fontWeight: FontWeight.w800,
                color: isDark ? AppTheme.textPrimary : const Color(0xFF0A0A0F),
              )),
          const SizedBox(height: 8),
          Text(
            p.description,
            style: TextStyle(
              fontSize: isTablet ? 16 : 14,
              color: AppTheme.textSecondary,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 20),

          // Details Table
          Text('Product Details',
              style: TextStyle(
                fontSize: isTablet ? 20 : 16,
                fontWeight: FontWeight.w800,
                color: isDark ? AppTheme.textPrimary : const Color(0xFF0A0A0F),
              )),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? AppTheme.surface : const Color(0xFFF8F8FF),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.border),
            ),
            child: Column(
              children: [
                _infoRow('Brand', p.brand),
                const Divider(),
                _infoRow('Category', p.category),
                const Divider(),
                _infoRow('Rating', '${p.rating}/5.0 ⭐'),
                const Divider(),
                _infoRow('Discount', '${p.discountPercentage.toStringAsFixed(1)}%',
                    valueColor: AppTheme.red),
                const Divider(),
                _infoRow(
                  'Stock',
                  p.inStock ? '${p.stock} units' : 'Out of Stock',
                  valueColor: p.inStock ? AppTheme.green : AppTheme.red,
                ),
              ],
            ),
          ),
          const SizedBox(height: 100),
        ],
      ),
    );
  }

  // ─── Bottom CTA

  Widget _buildBottomBar(Product p, bool isDark, bool isFav, FavoritesProvider fav) {
    final isTablet = _isTablet(context);
    final screenWidth = MediaQuery.of(context).size.width;

    final bar = Container(
      padding: EdgeInsets.fromLTRB(
        isTablet ? 28 : 20, 12,
        isTablet ? 28 : 20,
        MediaQuery.of(context).padding.bottom + 12,
      ),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.surface : Colors.white,
        border: Border(top: BorderSide(color: AppTheme.border, width: 1)),
      ),
      child: Row(
        children: [
          // Favorite button
          GestureDetector(
            onTap: () => fav.toggle(p),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: EdgeInsets.all(isTablet ? 16 : 14),
              decoration: BoxDecoration(
                color: isFav
                    ? AppTheme.red
                    : (isDark ? AppTheme.card : const Color(0xFFF0F0FF)),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                    color: isFav ? AppTheme.red : AppTheme.border),
              ),
              child: Icon(
                isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                color: isFav ? Colors.white : AppTheme.textSecondary,
                size: isTablet ? 26 : 22,
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Add to Cart
          Expanded(
            child: FilledButton.icon(
              onPressed: p.inStock ? () {} : null,
              icon: Icon(Icons.shopping_cart_rounded, size: isTablet ? 22 : 18),
              label: Text(
                p.inStock ? 'Add to Cart' : 'Out of Stock',
                style: TextStyle(
                  fontSize: isTablet ? 17 : 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              style: FilledButton.styleFrom(
                backgroundColor: AppTheme.primary,
                disabledBackgroundColor: AppTheme.textMuted,
                padding: EdgeInsets.symmetric(vertical: isTablet ? 18 : 16),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
            ),
          ),
        ],
      ),
    );

    // On wide tablets, constrain the bar width and center it
    if (isTablet && screenWidth > 800) {
      return Align(
        alignment: Alignment.center,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: bar,
        ),
      );
    }
    return bar;
  }

  // ─── Build ─────

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    final fav = context.watch<FavoritesProvider>();
    final isFav = fav.isFavorite(p.id);
    final images = p.images.isEmpty ? [p.thumbnail] : p.images;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isTablet = _isTablet(context);
    final isLandscape = _isLandscape(context);

    // ── AppBar actions (shared) ─────────────────────────────────────────────
    final appBarActions = [
      GestureDetector(
        onTap: _share,
        child: Container(
          margin: const EdgeInsets.all(8),
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
              color: Colors.black54, shape: BoxShape.circle),
          child: const Icon(Icons.share_rounded, color: Colors.white, size: 18),
        ),
      ),
      GestureDetector(
        onTap: () => fav.toggle(p),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.all(8),
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: isFav ? AppTheme.red : Colors.black54,
            shape: BoxShape.circle,
          ),
          child: Icon(
            isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
            color: Colors.white, size: 18,
          ),
        ),
      ),
    ];

    // ── TABLET LANDSCAPE — Side-by-side layout ──────────────────────────────
    if (isTablet && isLandscape) {
      return Scaffold(
        body: SafeArea(
          child: Row(
            children: [
              // Left: image gallery
              Expanded(
                flex: 5,
                child: Stack(
                  children: [
                    _buildGallery(images, isDark),
                    // Back button
                    Positioned(
                      top: 12, left: 12,
                      child: GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                              color: Colors.black54, shape: BoxShape.circle),
                          child: const Icon(Icons.arrow_back_ios_new_rounded,
                              color: Colors.white, size: 18),
                        ),
                      ),
                    ),
                    // Share + Fav
                    Positioned(
                      top: 12, right: 12,
                      child: Row(children: appBarActions),
                    ),
                  ],
                ),
              ),
              // Right: details + CTA
              Expanded(
                flex: 5,
                child: Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        child: _buildContent(p, isDark, isFav, fav),
                      ),
                    ),
                    _buildBottomBar(p, isDark, isFav, fav),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    // ── PHONE / TABLET PORTRAIT — Scrollable SliverAppBar layout ───────────
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: _galleryHeight(context),
            pinned: true,
            leading: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                margin: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                    color: Colors.black54, shape: BoxShape.circle),
                child: const Icon(Icons.arrow_back_ios_new_rounded,
                    color: Colors.white, size: 18),
              ),
            ),
            actions: appBarActions,
            flexibleSpace: FlexibleSpaceBar(
              background: _buildGallery(images, isDark),
            ),
          ),

          // Centered max-width wrapper for wide tablets in portrait
          SliverToBoxAdapter(
            child: isTablet
                ? Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: _buildContent(p, isDark, isFav, fav),
              ),
            )
                : _buildContent(p, isDark, isFav, fav),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomBar(p, isDark, isFav, fav),
    );
  }
}