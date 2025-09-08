import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hiracosmetics/core/constants/constants.dart';
import 'package:hiracosmetics/core/enums/category.dart';
import 'package:hiracosmetics/features/product/data/models/product.dart';
import 'package:hiracosmetics/features/product/presentation/provider/product_provider.dart';
import 'package:hiracosmetics/features/product/presentation/screen/add_category.dart';
import 'package:hiracosmetics/features/product/presentation/screen/widgets/category_card.dart';
import 'package:hiracosmetics/features/product/presentation/screen/widgets/order_card.dart';
import 'package:hiracosmetics/features/product/presentation/screen/widgets/overview.dart';

/// Holds the selected month as an integer (1–12)
final selectedMonthProvider = StateProvider<int>((ref) => DateTime.now().month);

/// FutureProviders for stats
final monthlyStatsProvider = FutureProvider.family<Map<String, dynamic>, int>((
  ref,
  month,
) {
  return ref.read(productNotifierProvider.notifier).getMonthlyStats(month);
});

final mostSoldProductsProvider = FutureProvider.family<List<Product>, int>((
  ref,
  month,
) {
  return ref.read(productNotifierProvider.notifier).getMostSoldProducts(month);
});

final categoryPerformanceProvider =
    FutureProvider.family<Map<String, dynamic>, int>((ref, month) {
      return ref
          .read(productNotifierProvider.notifier)
          .getCategoryPerformance(month);
    });

class MonthlyStatsPage extends ConsumerWidget {
  const MonthlyStatsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedMonth = ref.watch(selectedMonthProvider);

    final monthlyStats = ref.watch(monthlyStatsProvider(selectedMonth));
    final mostSoldProducts = ref.watch(mostSoldProductsProvider(selectedMonth));
    final categoryPerformance = ref.watch(
      categoryPerformanceProvider(selectedMonth),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Monthly Stats')),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(monthlyStatsProvider(selectedMonth));
          ref.invalidate(mostSoldProductsProvider(selectedMonth));
          ref.invalidate(categoryPerformanceProvider(selectedMonth));
        },
        child: ListView(
          padding: const EdgeInsets.all(8),
          children: [
            const SizedBox(height: 12),

            // 🔽 Month selector dropdown
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: DropdownButton<int>(
                value: selectedMonth,
                isExpanded: true,
                items: List.generate(
                  12,
                  (index) => DropdownMenuItem(
                    value: index + 1,
                    child: Text(months[index]),
                  ),
                ),
                onChanged: (value) {
                  if (value != null) {
                    ref.read(selectedMonthProvider.notifier).state = value;
                  }
                },
              ),
            ),
            const SizedBox(height: 12),

            // 🔄 Stats section
            monthlyStats.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => Center(child: Text('Error: $error')),
              data:
                  (data) => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Overview
                      const Padding(
                        padding: EdgeInsets.only(left: 8.0),
                        child: Text(
                          "Overview",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      OverviewCard(
                        icon: Icons.attach_money,
                        label: "Total Revenue",
                        count: data['revenue'],
                        borderColor: Colors.blue,
                      ),
                      OverviewCard(
                        icon: Icons.trending_up,
                        label: "Total Profit",
                        count: data['profit'],
                        borderColor: Colors.green,
                      ),
                      OverviewCard(
                        icon: Icons.arrow_upward,
                        label: "Total Sales",
                        count: data['salesCount'],
                        borderColor: Colors.blue,
                      ),
                      OverviewCard(
                        icon: Icons.shopping_cart,
                        label: "Total Products Sold",
                        count: data['totalProductsSold'],
                        borderColor: Colors.green,
                      ),
                      const SizedBox(height: 16),

                      // Most Sold Products
                      const Padding(
                        padding: EdgeInsets.only(left: 8.0),
                        child: Text(
                          "Most Sold Products",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      mostSoldProducts.when(
                        loading:
                            () => const Center(
                              child: CircularProgressIndicator(),
                            ),
                        error:
                            (error, _) => Center(child: Text('Error: $error')),
                        data: (products) {
                          if (products.isEmpty) {
                            return const Center(
                              child: Text(
                                'No sold products found for this month.',
                                style: TextStyle(color: Colors.grey),
                              ),
                            );
                          }
                          return Column(
                            children:
                                products.asMap().entries.map((entry) {
                                  final index = entry.key;
                                  final product = entry.value;
                                  return OrderCard(
                                    rank: index + 1,
                                    label: product.name,
                                    count: product.soldQuantity,
                                    borderColor: const Color(0xFF1A237E),
                                  );
                                }).toList(),
                          );
                        },
                      ),
                      const SizedBox(height: 16),

                      // Category Performance
                      const Padding(
                        padding: EdgeInsets.only(left: 8.0),
                        child: Text(
                          "Category Performance",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8.0),
                      categoryPerformance.when(
                        loading:
                            () => const Center(
                              child: CircularProgressIndicator(),
                            ),
                        error:
                            (error, _) => Center(child: Text('Error: $error')),
                        data:
                            (performance) => Column(
                              children:
                                  performance.entries.map((entry) {
                                    final category = entry.key;
                                    final data = entry.value;
                                    return CategoryCard(
                                      label: data['categoryName'] ?? '',
                                      icon:
                                          categoryIcons[category] ??
                                          Icons.category,
                                      productSold: data['productsSold'] ?? 0,
                                      revenue: data['revenue'] ?? 0,
                                      profit: data['profit'] ?? 0,
                                      borderColor: Colors.blue,
                                    );
                                  }).toList(),
                            ),
                      ),
                      const SizedBox(height: 16),

                      // Add category button
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () => _showAddCategoryDialog(context),
                          child: Text(
                            'Add Category',
                            style: TextStyle(
                              color:
                                  Theme.of(context).textTheme.bodyMedium?.color,
                            ),
                          ),
                        ),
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

void _showAddCategoryDialog(BuildContext context) {
  showDialog(
    context: context,
    builder: (context) {
      return AddCategoryDialog();
    },
  );
}
