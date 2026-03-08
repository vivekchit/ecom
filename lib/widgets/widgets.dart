import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import '../../models/product.dart';
import '../../providers/favorites_provider.dart';
import '../../theme/app_theme.dart';

//─ Star Rating──────────────────
class StarRating extends StatelessWidget {
  final double rating;
  final double size;
  const StarRating({super.key, required this.rating, this.size = 14});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ...List.generate(5, (i) {
          final filled = i < rating.round();
          return Icon(
            filled ? Icons.star_rounded : Icons.star_outline_rounded,
            size: size,
            color: AppTheme.gold,
          );
        }),
        const SizedBox(width: 4),
        Text(
          rating.toStringAsFixed(1),
          style: TextStyle(
            fontSize: size - 2,
            color: AppTheme.textSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

//─ Skeleton Card─────────────────
class SkeletonCard extends StatelessWidget {
  const SkeletonCard({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final base = isDark ? AppTheme.card : Colors.grey.shade200;
    final highlight = isDark ? const Color(0xFF2A2A3A) : Colors.grey.shade100;
    return Shimmer.fromColors(
      baseColor: base,
      highlightColor: highlight,
      child: Card(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 160,
              decoration: BoxDecoration(
                color: base,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(height: 12, width: double.infinity, color: base, margin: const EdgeInsets.only(bottom: 6)),
                  Container(height: 10, width: 120, color: base, margin: const EdgeInsets.only(bottom: 6)),
                  Container(height: 10, width: 80, color: base),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

//─ Product Card
class ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback onTap;

  const ProductCard({super.key, required this.product, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final fav = context.watch<FavoritesProvider>();
    final isFav = fav.isFavorite(product.id);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final width = MediaQuery.of(context).size.width;

    // responsive scale
    final imageHeight = width * 0.38;
    final iconSize = width * 0.04;
    final titleSize = width * 0.032;
    final priceSize = width * 0.038;
    final smallText = width * 0.025;

    return GestureDetector(
      onTap: onTap,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// IMAGE
            Stack(
              children: [
                SizedBox(
                  height: imageHeight,
                  width: double.infinity,
                  child: CachedNetworkImage(
                    imageUrl: product.thumbnail,
                    fit: BoxFit.cover,
                    placeholder: (_, __) => Shimmer.fromColors(
                      baseColor: isDark ? AppTheme.card : Colors.grey.shade200,
                      highlightColor: isDark
                          ? const Color(0xFF2A2A3A)
                          : Colors.grey.shade100,
                      child: Container(
                          color:
                          isDark ? AppTheme.card : Colors.grey.shade200),
                    ),
                    errorWidget: (_, __, ___) => Container(
                      color: isDark
                          ? AppTheme.surface
                          : Colors.grey.shade100,
                      child: Icon(
                        Icons.image_not_supported_outlined,
                        color: AppTheme.textMuted,
                        size: iconSize * 2,
                      ),
                    ),
                  ),
                ),

                /// CATEGORY BADGE
                Positioned(
                  top: 8,
                  left: 8,
                  child: Container(
                    padding:
                    EdgeInsets.symmetric(horizontal: width * 0.02, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppTheme.border),
                    ),
                    child: Text(
                      product.category,
                      style: TextStyle(
                        color: AppTheme.primaryLight,
                        fontSize: smallText,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                ),

                /// FAVORITE BUTTON
                Positioned(
                  top: 6,
                  right: 6,
                  child: GestureDetector(
                    onTap: () => fav.toggle(product),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: iconSize * 2.2,
                      height: iconSize * 2.2,
                      decoration: BoxDecoration(
                        color: isFav ? AppTheme.red : Colors.black45,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        isFav
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        size: iconSize,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),

                /// DISCOUNT BADGE
                if (product.discountPercentage > 5)
                  Positioned(
                    bottom: 8,
                    right: 8,
                    child: Container(
                      padding: EdgeInsets.symmetric(
                          horizontal: width * 0.015, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppTheme.red,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '-${product.discountPercentage.round()}%',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: smallText,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
              ],
            ),

            /// DETAILS
            Padding(
              padding: EdgeInsets.fromLTRB(
                  width * 0.025, width * 0.025, width * 0.025, width * 0.03),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: titleSize,
                      fontWeight: FontWeight.w700,
                      color: isDark
                          ? AppTheme.textPrimary
                          : const Color(0xFF0A0A0F),
                      height: 1.3,
                    ),
                  ),

                  SizedBox(height: width * 0.015),

                  StarRating(
                    rating: product.rating,
                    size: iconSize * 0.9,
                  ),

                  SizedBox(height: width * 0.015),

                  Row(
                    children: [
                      Text(
                        '\$${product.price.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontSize: priceSize,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.primary,
                        ),
                      ),

                      if (product.discountPercentage > 5) ...[
                        SizedBox(width: width * 0.015),
                        Text(
                          '\$${(product.price / (1 - product.discountPercentage / 100)).toStringAsFixed(0)}',
                          style: TextStyle(
                            fontSize: smallText,
                            decoration: TextDecoration.lineThrough,
                            color: AppTheme.textMuted,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

//─ Empty State───────────────────
class EmptyState extends StatelessWidget {
  final String icon;
  final String title;
  final String subtitle;
  final VoidCallback? onRetry;

  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(icon, style: const TextStyle(fontSize: 60)),
            const SizedBox(height: 16),
            Text(title,
                style: const TextStyle(
                  fontSize: 18, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
            const SizedBox(height: 8),
            Text(subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14, color: AppTheme.textSecondary)),
            if (onRetry != null) ...[
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded, size: 16),
                label: const Text('Try Again'),
                style: FilledButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

//─ Sort Bottom Sheet──────────────
enum SortOption { none, priceLow, priceHigh, ratingHigh, ratingLow }

class SortBottomSheet extends StatelessWidget {
  final SortOption current;
  final ValueChanged<SortOption> onSelected;

  const SortBottomSheet({super.key, required this.current, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    final options = [
      (SortOption.none, Icons.sort_rounded, 'Default'),
      (SortOption.priceLow, Icons.arrow_upward_rounded, 'Price: Low to High'),
      (SortOption.priceHigh, Icons.arrow_downward_rounded, 'Price: High to Low'),
      (SortOption.ratingHigh, Icons.star_rounded, 'Rating: High to Low'),
      (SortOption.ratingLow, Icons.star_outline_rounded, 'Rating: Low to High'),
    ];

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark ? AppTheme.surface : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 40, height: 4, decoration: BoxDecoration(
              color: AppTheme.textMuted, borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 20),
          const Align(
            alignment: Alignment.centerLeft,
            child: Text('Sort By',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppTheme.primary)),
          ),
          const SizedBox(height: 12),
          ...options.map((o) => ListTile(
            leading: Icon(o.$2, color: current == o.$1 ? const Color(0xFF0A0A0F) : AppTheme.textSecondary),
            title: Text(o.$3,
                style: TextStyle(
                  color: current == o.$1 ? AppTheme.primary : AppTheme.primary,
                  fontWeight: current == o.$1 ? FontWeight.w700 : FontWeight.w500,
                )),
            trailing: current == o.$1
                ? const Icon(Icons.check_circle_rounded, color: AppTheme.primary)
                : null,
            onTap: () { onSelected(o.$1); Navigator.pop(context); },
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          )),
        ],
      ),
    );
  }
}
