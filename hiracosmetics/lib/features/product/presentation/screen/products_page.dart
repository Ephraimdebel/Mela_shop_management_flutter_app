import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hiracosmetics/core/configs/router-configs/route_names.dart';
import 'package:hiracosmetics/core/configs/theme/theme_provider.dart';
import 'package:hiracosmetics/core/dialogs/delete_dialog.dart';
import 'package:hiracosmetics/core/dialogs/logout_dialog.dart';
import 'package:hiracosmetics/core/enums/menu_action.dart';
import 'package:hiracosmetics/features/auth/presentation/controller/auth/auth_provider.dart';
import 'package:hiracosmetics/features/category/presentation/category/category_provider.dart';
import 'package:hiracosmetics/features/product/data/models/product.dart';
import 'package:hiracosmetics/features/product/presentation/provider/product_provider.dart';
import 'package:hiracosmetics/features/product/presentation/screen/sell_product.dart';
import 'package:hiracosmetics/features/product/presentation/screen/widgets/product_card.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

final selectedCategoryProvider = StateProvider<int?>((ref) => null);

// class ProductsPage extends ConsumerWidget {
//   const ProductsPage({super.key});

//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final selectedCategory = ref.watch(selectedCategoryProvider);
//     final unfilteredProducts = ref.watch(productNotifierProvider);
//     final categories = ref.watch(categoryNotifierProvider);

//     // ✅ Filter products safely
//     final filteredProducts =
//         selectedCategory == null
//             ? unfilteredProducts
//             : unfilteredProducts
//                 .where((p) => p.categoryId == selectedCategory)
//                 .toList();

//     onSellProduct(product) => _sellProduct(context, product);

//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Products'),
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.add),
//             onPressed: () {
//               context.pushNamed(RouteNames.addProduct);
//             },
//           ),
//           PopupMenuButton<MenuAction>(
//             icon: const Icon(Icons.more_vert),
//             onSelected: (value) async {
//               switch (value) {
//                 case MenuAction.logout:
//                   final shouldLogout = await showLogOutDialog(context);
//                   if (shouldLogout) {
//                     // ✅ Clear both auth + products cache
//                     ref.read(authNotifierProvider.notifier).signOut();
//                     ref.invalidate(productNotifierProvider);
//                   }
//               }
//             },
//             itemBuilder:
//                 (context) => [
//                   const PopupMenuItem(
//                     value: MenuAction.logout,
//                     child: Text('Logout'),
//                   ),
//                 ],
//           ),
//         ],
//       ),
//       body: Column(
//         children: [
//           // ✅ Category filter with "All"
//           SizedBox(
//             height: 65,
//             child:
//                 categories == null || categories.isEmpty
//                     ? const Center(
//                       child: Text(
//                         "No categories available",
//                         style: TextStyle(
//                           fontSize: 16,
//                           fontWeight: FontWeight.w500,
//                           color: Colors.grey,
//                         ),
//                       ),
//                     )
//                     : ListView.builder(
//                       scrollDirection: Axis.horizontal,
//                       itemCount: categories.length + 1, // +1 for "All"
//                       itemBuilder: (context, index) {
//                         if (index == 0) {
//                           final selected = selectedCategory == null;
//                           return GestureDetector(
//                             onTap: () {
//                               ref
//                                   .read(selectedCategoryProvider.notifier)
//                                   .state = null;
//                             },
//                             child: Container(
//                               margin: const EdgeInsets.symmetric(
//                                 horizontal: 8,
//                                 vertical: 16,
//                               ),
//                               padding: const EdgeInsets.symmetric(
//                                 horizontal: 12,
//                               ),
//                               decoration: BoxDecoration(
//                                 color:
//                                     selected
//                                         ? Colors.white
//                                         : const Color(0xFF1A237E),
//                                 borderRadius: BorderRadius.circular(6),
//                               ),
//                               alignment: Alignment.center,
//                               child: Text(
//                                 "All",
//                                 style: TextStyle(
//                                   color:
//                                       selected
//                                           ? const Color(0xFF1A237E)
//                                           : Colors.white70,
//                                   fontWeight: FontWeight.bold,
//                                 ),
//                               ),
//                             ),
//                           );
//                         } else {
//                           final category = categories[index - 1];
//                           final selected = selectedCategory == category.id;

//                           return GestureDetector(
//                             onTap: () {
//                               ref
//                                   .read(selectedCategoryProvider.notifier)
//                                   .state = category.id;
//                             },
//                             child: Container(
//                               margin: const EdgeInsets.symmetric(
//                                 horizontal: 8,
//                                 vertical: 16,
//                               ),
//                               padding: const EdgeInsets.symmetric(
//                                 horizontal: 12,
//                               ),
//                               decoration: BoxDecoration(
//                                 color:
//                                     selected
//                                         ? Colors.white
//                                         : const Color(0xFF1A237E),
//                                 borderRadius: BorderRadius.circular(6),
//                               ),
//                               alignment: Alignment.center,
//                               child: Text(
//                                 category.name ?? "Unnamed",
//                                 style: TextStyle(
//                                   color:
//                                       selected
//                                           ? const Color(0xFF1A237E)
//                                           : Colors.white70,
//                                   fontWeight: FontWeight.bold,
//                                 ),
//                               ),
//                             ),
//                           );
//                         }
//                       },
//                     ),
//           ),

//           // ✅ Products list with pull-to-refresh
//           Expanded(
//             child: Builder(
//               builder: (context) {
//                 final productNotifier = ref.watch(
//                   productNotifierProvider.notifier,
//                 );
//                 final isLoading = productNotifier.isLoading;

//                 if (isLoading) {
//                   return const Center(child: CircularProgressIndicator());
//                 }

//                 return RefreshIndicator(
//                   onRefresh: () async {
//                     await productNotifier.loadProducts();
//                   },
//                   child:
//                       filteredProducts.isEmpty
//                           ? ListView(
//                             physics:
//                                 const AlwaysScrollableScrollPhysics(), // 👈 important
//                             children: const [
//                               SizedBox(
//                                 height: 400,
//                                 child: Center(
//                                   child: Text(
//                                     "No products available",
//                                     style: TextStyle(
//                                       fontSize: 18,
//                                       fontWeight: FontWeight.bold,
//                                       color: Colors.grey,
//                                     ),
//                                   ),
//                                 ),
//                               ),
//                             ],
//                           )
//                           : ListView.builder(
//                             padding: const EdgeInsets.all(4),
//                             itemCount: filteredProducts.length,
//                             itemBuilder: (context, index) {
//                               final product = filteredProducts[index];
//                               return ProductCard(
//                                 icon: Icons.spa,
//                                 category: product.type ?? "Unknown",
//                                 label: product.name,
//                                 count:
//                                     (product.quantity ?? 0) -
//                                     (product.soldQuantity ?? 0),
//                                 borderColor: const Color(0xFF1A237E),
//                                 buyPrice: product.buyPrice ?? 0,
//                                 date:
//                                     product.createdAt?.toIso8601String() ?? '',
//                                 onClick: () {
//                                   _sellProduct(context, product);
//                                 },
//                                 onTap: () {
//                                   context.pushNamed(
//                                     RouteNames.editProduct,
//                                     pathParameters: {
//                                       'id': product.id?.toString() ?? '',
//                                     },
//                                   );
//                                 },
//                                 onDelete: () async {
//                                   final confirmed = await showDeleteDialog(
//                                     context,
//                                   );
//                                   if (confirmed) {
//                                     await ref
//                                         .read(productNotifierProvider.notifier)
//                                         .deleteProduct(product.id.toString());
//                                   }
//                                 },
//                               );
//                             },
//                           ),
//                 );
//               },
//             ),
//           ),
//           const SizedBox(height: 16),
//         ],
//       ),
//     );
//   }
// }

// void _sellProduct(BuildContext context, Product product) {
//   showDialog(
//     context: context,
//     builder: (context) {
//       return SellProductDialog(product: product);
//     },
//   );
// }

class ProductsPage extends ConsumerWidget {
  const ProductsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedCategory = ref.watch(selectedCategoryProvider);
    final productAsync = ref.watch(
      productNotifierProvider,
    ); // AsyncValue<List<Product>>
    final categories = ref.watch(categoryNotifierProvider);
    final themeMode = ref.watch(themeProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Products'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              context.pushNamed(RouteNames.addProduct);
            },
          ),
          PopupMenuButton<MenuAction>(
            icon: const Icon(Icons.more_vert),
            onSelected: (value) async {
              switch (value) {
                case MenuAction.logout:
                  final shouldLogout = await showLogOutDialog(context);
                  if (shouldLogout) {
                    ref.read(authNotifierProvider.notifier).signOut();
                    ref.invalidate(productNotifierProvider); // Reset products
                  }
              }
            },
            itemBuilder:
                (context) => [
                  const PopupMenuItem(
                    value: MenuAction.logout,
                    child: Text('Logout'),
                  ),
                ],
          ),
          // Consumer(
          //   builder: (context, ref, _) {
          //     final themeMode = ref.watch(themeProvider);
          //     return SwitchListTile(
          //       title: const Text("Dark Mode"),
          //       value: themeMode == ThemeMode.dark,
          //       onChanged:
          //           (_) => ref.read(themeProvider.notifier).toggleTheme(),
          //     );
          //   },
          // ),
          Consumer(
            builder: (context, ref, _) {
              final themeMode = ref.watch(themeProvider);
              final isDark = themeMode == ThemeMode.dark;

              return IconButton(
                icon: Icon(
                  isDark ? Icons.light_mode : Icons.dark_mode, // 🌙 or ☀️
                  color: isDark ? Colors.white : Colors.black54, // adapt colors
                ),
                onPressed: () {
                  ref.read(themeProvider.notifier).toggleTheme();
                },
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Category filter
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
                                        ? Theme.of(context).colorScheme.primary
                                        : Theme.of(context).cardTheme.color,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                "All",
                                style: TextStyle(
                                  color:
                                      selected
                                          ? Theme.of(context).cardTheme.color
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
                                        ? Theme.of(context).colorScheme.primary
                                        : Theme.of(context).cardTheme.color,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                category.name ?? "Unnamed",
                                style: TextStyle(
                                  color:
                                      selected
                                          ? Theme.of(context).cardTheme.color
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

          // Products list
          Expanded(
            child: productAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error:
                  (err, stack) => Center(
                    child: Column(
                      children: [
                        Text('Check your internet connection'),
                        // reload button
                        ElevatedButton(
                          onPressed: () {
                            ref
                                .read(productNotifierProvider.notifier)
                                .loadProducts();
                          },
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
              data: (products) {
                // Filter products by selected category
                final filteredProducts =
                    selectedCategory == null
                        ? products
                        : products
                            .where((p) => p.categoryId == selectedCategory)
                            .toList();

                return RefreshIndicator(
                  onRefresh: () async {
                    await ref
                        .read(productNotifierProvider.notifier)
                        .loadProducts();
                  },
                  child:
                      filteredProducts.isEmpty
                          ? ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            children: const [
                              SizedBox(
                                height: 400,
                                child: Center(
                                  child: Text(
                                    "No products available",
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
                                icon: Icons.spa,
                                category: product.type ?? "Unknown",
                                label: product.name,
                                count:
                                    (product.quantity ?? 0) -
                                    (product.soldQuantity ?? 0),
                                borderColor:
                                    themeMode == ThemeMode.dark
                                        ? const Color(0xFF1A237E)
                                        : Color.fromARGB(255, 219, 217, 217),
                                buyPrice: product.buyPrice ?? 0,
                                date:
                                    product.createdAt?.toIso8601String() ?? '',
                                onClick: () => _sellProduct(context, product),
                                onTap: () {
                                  context.pushNamed(
                                    RouteNames.editProduct,
                                    pathParameters: {
                                      'id': product.id?.toString() ?? '',
                                    },
                                  );
                                },
                                onDelete: () async {
                                  final confirmed = await showDeleteDialog(
                                    context,
                                  );
                                  if (confirmed) {
                                    await ref
                                        .read(productNotifierProvider.notifier)
                                        .deleteProduct(product.id.toString());
                                  }
                                },
                              );
                            },
                          ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

void _sellProduct(BuildContext context, Product product) {
  showDialog(
    context: context,
    builder: (context) => SellProductDialog(product: product),
  );
}
