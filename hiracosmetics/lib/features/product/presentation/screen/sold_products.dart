import 'package:flutter/material.dart';
import 'package:hiracosmetics/core/configs/theme/theme_provider.dart';
import 'package:hiracosmetics/features/category/presentation/category/category_provider.dart';
import 'package:hiracosmetics/features/product/data/models/product.dart';
import 'package:hiracosmetics/features/product/presentation/provider/product_provider.dart';
import 'package:hiracosmetics/features/product/presentation/screen/widgets/product_card.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

// Provider to store which category is selected
final selectedCategoryProvider = StateProvider<int?>((ref) => null);

// Helper function: calculate single product profit
double calculateSingleProductProfit(Product product) {
  return (product.price - product.buyPrice) * product.soldQuantity;
}

// Sold products provider using stream
final soldProductsProvider = StreamProvider.autoDispose<List<Product>>((ref) {
  return ref.watch(productNotifierProvider.notifier).getSoldProducts();
});

// final soldProductsProvider = StreamProvider<List<Product>>((ref) {
//   // Read your notifier and call the stream method
//   return ref.read(productNotifierProvider.notifier).getSoldProducts();
// });

class SalesPage extends ConsumerWidget {
  const SalesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedCategory = ref.watch(selectedCategoryProvider);
    final asyncSoldProducts = ref.watch(soldProductsProvider);
    final categories = ref.watch(categoryNotifierProvider);
    final themeMode = ref.watch(themeProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Sales')),
      body: asyncSoldProducts.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Error: $error')),
        data: (soldProducts) {
          // Filter sold products by category
          final filteredProducts =
              selectedCategory == null
                  ? soldProducts
                  : soldProducts
                      .where((p) => p.categoryId == selectedCategory)
                      .toList();

          return Column(
            children: [
              // =============================
              // Category filter (horizontal list)
              // =============================
              SizedBox(
                height: 65,
                child:
                    categories == null || categories.isEmpty
                        ? const Center(
                          child: Text(
                            "No categories available",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              color: Colors.grey,
                            ),
                          ),
                        )
                        : ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: categories.length + 1,
                          itemBuilder: (context, index) {
                            if (index == 0) {
                              final selected = selectedCategory == null;
                              return GestureDetector(
                                onTap: () {
                                  ref
                                      .read(selectedCategoryProvider.notifier)
                                      .state = null;
                                },
                                child: Container(
                                  margin: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 16,
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                  ),
                                  decoration: BoxDecoration(
                                    color:
                                        selected
                                            ? Theme.of(
                                              context,
                                            ).colorScheme.primary
                                            : Theme.of(context).cardTheme.color,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    'All',
                                    style: TextStyle(
                                      color:
                                          selected
                                              ? Theme.of(
                                                context,
                                              ).cardTheme.color
                                              : Theme.of(
                                                context,
                                              ).colorScheme.onSurface,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              );
                            } else {
                              final category = categories[index - 1];
                              final selected = selectedCategory == category.id;
                              return GestureDetector(
                                onTap: () {
                                  ref
                                      .read(selectedCategoryProvider.notifier)
                                      .state = category.id;
                                },
                                child: Container(
                                  margin: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 16,
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                  ),
                                  decoration: BoxDecoration(
                                    color:
                                        selected
                                            ? Theme.of(
                                              context,
                                            ).colorScheme.primary
                                            : Theme.of(context).cardTheme.color,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    category.name ?? 'unknown',
                                    style: TextStyle(
                                      color:
                                          selected
                                              ? Theme.of(
                                                context,
                                              ).cardTheme.color
                                              : Theme.of(
                                                context,
                                              ).colorScheme.onSurface,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              );
                            }
                          },
                        ),
              ),

              // =============================
              // Products grid (with RefreshIndicator)
              // =============================
              Expanded(
                child: RefreshIndicator(
                  // When user pulls down → refresh products
                  onRefresh: () async {
                    // Re-fetch sold products from controller
                    ref.refresh(
                      soldProductsProvider,
                    ); // triggers re-subscription and refetch
                    await Future.delayed(
                      const Duration(milliseconds: 300),
                    ); // op
                  },
                  child:
                      filteredProducts.isEmpty
                          ? ListView(
                            physics:
                                const AlwaysScrollableScrollPhysics(), // 👈 important
                            children: const [
                              SizedBox(
                                height: 400, // so you can drag
                                child: Center(
                                  child: Text(
                                    "No sold products available",
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          )
                          : ListView.builder(
                            padding: const EdgeInsets.all(4),
                            itemCount: filteredProducts.length,
                            itemBuilder: (context, index) {
                              final product = filteredProducts[index];
                              return ProductCard(
                                icon: Icons.shopping_bag,
                                category: product.type ?? 'unknown',
                                label: product.name,
                                count: product.soldQuantity,
                                borderColor:
                                    themeMode == ThemeMode.dark
                                        ? const Color(0xFF1A237E)
                                        : Color.fromARGB(255, 219, 217, 217),
                                buyPrice: calculateSingleProductProfit(product),
                                price: product.price,
                                date: product.saledAt?.toIso8601String() ?? '',
                              );
                            },
                          ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
