import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/product_provider.dart';
import '../widgets/product_tile.dart';

class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favorites = ref.watch(favoritesProvider);
    final productsAsync = ref.watch(productsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Ulubione')),
      body: productsAsync.when(
        data: (products) {
          final favProducts =
              products.where((p) => favorites.contains(p.id)).toList();

          if (favProducts.isEmpty) {
            return const Center(child: Text("Brak ulubionych produktów."));
          }

          return ListView.builder(
            itemCount: favProducts.length,
            itemBuilder: (_, i) {
              final product = favProducts[i];

              return Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8.0,
                  vertical: 4.0,
                ),
                child: Dismissible(
                  key: ValueKey(product.id),
                  direction: DismissDirection.startToEnd, // swipe w prawo
                  background: Container(
                    decoration: BoxDecoration(
                      color: Colors.redAccent,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(12),
                        bottomLeft: Radius.circular(12),
                      ),
                    ),
                    alignment: Alignment.centerLeft,
                    padding: const EdgeInsets.only(left: 20),
                    child: const Icon(
                      Icons.delete,
                      color: Colors.white,
                      size: 32,
                    ),
                  ),
                  onDismissed: (_) {
                    ref.read(favoritesProvider.notifier).toggle(product.id);
                    final removedProduct = product;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          '${removedProduct.name} usunięto z ulubionych',
                        ),
                        action: SnackBarAction(
                          label: 'COFNIJ',
                          onPressed: () {
                            ref
                                .read(favoritesProvider.notifier)
                                .toggle(removedProduct.id);
                          },
                        ),
                        duration: const Duration(seconds: 3),
                      ),
                    );
                  },
                  child: ProductTile(product: product),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => const Center(child: Text('Błąd ładowania')),
      ),
    );
  }
}
