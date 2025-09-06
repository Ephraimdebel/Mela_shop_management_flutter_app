import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:hiracosmetics/features/product/data/data-source/firebase_product_data_source.dart';
import 'package:hiracosmetics/features/product/data/data-source/product_data_source_rest_impl.dart';
import 'package:hiracosmetics/features/product/data/models/product.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'product_data_source.g.dart';

@Riverpod(keepAlive: true)
ProductDataSource productDataSource(Ref ref) {
  return ProductDataSourceRestImpl(ref);
}
abstract class ProductDataSource {
  Future<void> addProduct(Product product);
  Future<List<Product>> getProducts();
  Future<void> updateProduct(Product product);
  Future<void> deleteProduct(String id);
  Stream<Map<String, dynamic>> dailyStats();
  // sale product
  Future<void> sellProduct({
    required int productId,
    required int quantitySold,
    required double sellingPrice,});

  // get sold products
  Stream<List<Product>> getSoldProducts();

  // get monthly stats with month
  Future<Map<String, dynamic>> monthlyStats(int month);

  // most sold product in that month
  Future<List<Product>> mostSoldProducts(int month);

  // get each category performance per month
  Future<Map<String, dynamic>> categoryPerformance(int month);

  // get product by id
  Future<Product?> getProductById(String id);
}