import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/favorites_provider.dart';
import '../../widgets/widgets.dart';
import '../../theme/app_theme.dart';
import 'detail_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final fav = context.watch<FavoritesProvider>();
    final products = fav.favorites;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Text('Favorites'),
            const SizedBox(width: 8),
            if (products.isNotEmpty)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppTheme.red,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text('${products.length}',
                    style: const TextStyle(
                      fontSize: 11, color: Colors.white, fontWeight: FontWeight.w800)),
              ),
          ],
        ),
        actions: [
          if (products.isNotEmpty)
            TextButton.icon(
              onPressed: () => _showClearDialog(context, fav),
              icon: const Icon(Icons.delete_outline_rounded, size: 16, color: AppTheme.red),
              label: const Text('Clear All',
                  style: TextStyle(color: AppTheme.red, fontSize: 13)),
            ),
        ],
      ),
      body: products.isEmpty
          ? const EmptyState(
              icon: '💝',
              title: 'No Favorites Yet',
              subtitle: 'Tap the heart icon on any product to save it here.',
            )
          : GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12,
                childAspectRatio: 0.68,
              ),
              itemCount: products.length,
              itemBuilder: (_, i) => ProductCard(
                product: products[i],
                onTap: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => DetailScreen(product: products[i]))),
              ),
            ),
    );
  }

  void _showClearDialog(BuildContext context, FavoritesProvider fav) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: Theme.of(context).brightness == Brightness.dark
            ? AppTheme.surface : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Clear Favorites?',
            style: TextStyle(fontWeight: FontWeight.w800, color: AppTheme.textPrimary)),
        content: const Text('All your saved favorites will be removed.',
            style: TextStyle(color: AppTheme.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: AppTheme.textSecondary)),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.red,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () {
              for (final p in List.from(fav.favorites)) fav.toggle(p);
              Navigator.pop(context);
            },
            child: const Text('Clear All'),
          ),
        ],
      ),
    );
  }
}
