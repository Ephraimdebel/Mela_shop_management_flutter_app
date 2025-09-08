import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hiracosmetics/core/extensions/better_client.dart';
import 'package:hiracosmetics/features/product/data/data-source/product_data_source.dart';
import 'package:hiracosmetics/features/product/data/models/product.dart';

class ProductDataSourceRestImpl implements ProductDataSource {
  final Ref ref;

  ProductDataSourceRestImpl(this.ref);

  @override
  Future<void> addProduct(Product product) async {
    try {
      final dio = await ref.getBetterDio();
      await dio.post("/products/add", data: product.toJson());
    } catch (e) {
      // print('Error adding product: $e');
      throw Exception("Error adding product: $e");
    }
  }

  @override
  Future<List<Product>> getProducts() async {
    try{

    final dio = await ref.getBetterDio();
    final response = await dio.get("/products");
    return (response.data as List)
        .map((json) => Product.fromJson(json))
        .toList();
    } catch (e) {
      // print('Error fetching products: $e');
      throw Exception("Error fetching products: $e");
    }
  }

  @override
  Future<void> updateProduct(Product product) async {
    // print('Updating product: ${product}');
    try {
      final dio = await ref.getBetterDio();
      await dio.put("/products/update", data: product.toJson());
    } catch (e) {
      print('Error updating product: $e');
      throw Exception("Error updating product: $e");
    }
  }

  @override
  Future<void> deleteProduct(String id) async {
    try {
      final dio = await ref.getBetterDio();
      await dio.delete("/products/$id");
    } catch (e) {
      print('Error deleting product: $e');
      throw Exception("Error deleting product: $e");
    }
  }

  @override
  Future<Map<String, dynamic>> categoryPerformance(int month) async {
    try {
      final dio = await ref.getBetterDio();
      final response = await dio.get(
        "/products/category_performance",
        queryParameters: {"month": month},
      );
      return response.data;
    } catch (e) {
      throw Exception("error fetching daily stats $e");
    }
  }

  @override
  Stream<Map<String, dynamic>> dailyStats() async* {
    try {
      final dio = await ref.getBetterDio();
      final response = await dio.get("/products/daily");
      yield response.data;
    } catch (e) {
      throw Exception("error feching daily stats $e");
    }
  }

  @override
  Future<Product?> getProductById(String id) async{
   try{
     final dio = await ref.getBetterDio();
     final response = await dio.get("/products/$id");
     return Product.fromJson(response.data);
   } catch (e) {
     print('Error fetching product by id: $e');
     throw Exception("Error fetching product by id: $e");
   }
  }

  @override
  Stream<List<Product>> getSoldProducts() async* {
    try {
      final dio = await ref.getBetterDio();
      final response = await dio.get("/products/sold");
      yield (response.data as List)
          .map((json) => Product.fromJson(json))
          .toList();
    } catch (e) {
      print('Error fetching sold products: $e');
      throw Exception("Error fetching sold products: $e");
    }
  }

  @override
  Future<Map<String, dynamic>> monthlyStats(int month) async {
    try {
      final dio = await ref.getBetterDio();
      final response = await dio.get(
        "/products/monthly",
        queryParameters: {"month": month},
      );
      return response.data;
    } catch (e) {
      throw Exception('Error fetching monthly stats: $e');
    }
  }

  @override
  Future<List<Product>> mostSoldProducts(int month) async {
    try {
      final dio = await ref.getBetterDio();
      final response = await dio.get(
        "/products/most_sold",
        queryParameters: {"month": month},
      );
      return (response.data as List)
          .map((json) => Product.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Error fetching most sold products: $e');
    }
  }

  @override
  Future<void> sellProduct ({
    required int productId,
    required int quantitySold,
    required double sellingPrice,
  }) async{
    try{
      final dio = await ref.getBetterDio();
      await dio.post("/products/sell", data: {
        "productId": productId,
        "quantitySold": quantitySold,
        "sellingPrice": sellingPrice,
      });
      print('Product sold successfully');
    } catch (e) {
      print('Error selling product: $e');
      throw Exception("Error selling product: $e");
    }
  }
}
