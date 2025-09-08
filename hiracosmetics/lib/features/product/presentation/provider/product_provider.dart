import 'package:flutter/material.dart';
import 'package:hiracosmetics/features/product/data/models/product.dart';
import 'package:hiracosmetics/features/product/domain/repositories/product_repo.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:uuid/uuid.dart';

part 'product_provider.g.dart';

@riverpod
class ProductNotifier extends _$ProductNotifier {
  @override
  Future<List<Product>> build() async {
    final result = await ref.read(productRepositoryProvider).getProducts();
    return result.fold(
      (error) => throw Exception(error), // AsyncValue will wrap this as error
      (products) => products,
    );
  }

  /// 🔹 Helper: safely get current product list
  List<Product> get _products => state.value ?? [];

  /// 🔹 Reload products
  Future<void> loadProducts() async {
    state = const AsyncValue.loading();
    try {
      final result = await ref.read(productRepositoryProvider).getProducts();
      state = result.fold(
        (error) => AsyncValue.error(error, StackTrace.current),
        (products) => AsyncValue.data(products),
      );
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  /// 🔹 Add new product
  Future<void> addProduct(
    String name,
    double buyPrice,
    int category,
    String categoryName,
    int quantity,
  ) async {
    final product = Product(
      id: const Uuid().v4().hashCode,
      name: name,
      price: buyPrice,
      buyPrice: buyPrice,
      quantity: quantity,
      soldQuantity: 0,
      isSaled: false,
      type: categoryName,
      categoryId: category,
      createdAt: null,
      saledAt: null,
    );

    final result = await ref.read(productRepositoryProvider).addProduct(product);
    result.fold(
      (error) => debugPrint('❌ Failed to add product: $error'),
      (_) => state = AsyncValue.data([product, ..._products]),
    );
  }

  /// 🔹 Sell product
  Future<void> sellProduct({
    required int productId,
    required int quantitySold,
    required double sellingPrice,
  }) async {
    final result = await ref.read(productRepositoryProvider).sellProduct(
          productId: productId,
          quantitySold: quantitySold,
          sellingPrice: sellingPrice,
        );

    result.fold(
      (error) => debugPrint('❌ Failed to sell product: $error'),
      (_) {
        state = AsyncValue.data(
          _products.map((product) {
            if (product.id == productId) {
              return product.copyWith(
                soldQuantity: product.soldQuantity + quantitySold,
                isSaled: product.soldQuantity + quantitySold >= product.quantity,
                price: sellingPrice,
                saledAt: DateTime.now(),
              );
            }
            return product;
          }).toList(),
        );
      },
    );
  }

  /// 🔹 Update product
  Future<void> updateProduct(Product product) async {
    final result = await ref.read(productRepositoryProvider).updateProduct(product);
    result.fold(
      (error) => debugPrint('❌ Failed to update product: $error'),
      (_) {
        state = AsyncValue.data(
          _products.map((p) => p.id == product.id ? product : p).toList(),
        );
      },
    );
  }

  /// 🔹 Delete product
  Future<void> deleteProduct(String id) async {
    final result = await ref.read(productRepositoryProvider).deleteProduct(id);
    result.fold(
      (error) => debugPrint('❌ Failed to delete product: $error'),
      (_) {
        state = AsyncValue.data(
          _products.where((p) => p.id.toString() != id).toList(),
        );
      },
    );
  }

  /// 🔹 Get product by ID
  Future<Product?> getProductById(String id) async {
    final either = await ref.read(productRepositoryProvider).getProductById(id);
    return either.fold(
      (error) {
        debugPrint('❌ Failed to load product: $error');
        return null;
      },
      (product) => product,
    );
  }

  /// 🔹 Streams
  Stream<List<Product>> getSoldProducts() {
    return ref.read(productRepositoryProvider).getSoldProducts().map(
          (either) => either.fold(
            (error) => throw Exception('Failed to load sold products: $error'),
            (products) => products,
          ),
        );
  }

  Stream<Map<String, dynamic>> getDailyStats() {
    return ref.read(productRepositoryProvider).dailyStats().map(
          (either) => either.fold(
            (error) => throw Exception('Failed to load daily stats: $error'),
            (stats) => stats,
          ),
        );
  }

  Future<Map<String, dynamic>> getMonthlyStats(int month) async {
    final result = await ref.read(productRepositoryProvider).monthlyStats(month);
    return result.fold(
      (error) => throw Exception('Failed to load monthly stats: $error'),
      (stats) => stats,
    );
  }

  Future<List<Product>> getMostSoldProducts(int month) async {
    final result = await ref.read(productRepositoryProvider).mostSoldProducts(month);
    return result.fold(
      (error) => throw Exception('Failed to load most sold products: $error'),
      (products) => products,
    );
  }

  Future<Map<String, dynamic>> getCategoryPerformance(int month) async {
    final result = await ref.read(productRepositoryProvider).categoryPerformance(month);
    return result.fold(
      (error) => throw Exception('Failed to load category performance: $error'),
      (performance) => performance,
    );
  }
}
