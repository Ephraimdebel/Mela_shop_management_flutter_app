import 'package:dartz/dartz.dart';
import '../../../../core/handlers/error-handler/error_handler.dart';
import 'package:hiracosmetics/features/product/data/data-source/product_data_source.dart';
import 'package:hiracosmetics/features/product/data/models/product.dart';
import 'package:hiracosmetics/features/product/domain/repositories/product_repo.dart';
class ProductRepoImpl implements ProductRepo {
  final ProductDataSource productDataSource;

  ProductRepoImpl({required this.productDataSource});
  @override
  Future<Either<String, Unit>> addProduct(Product product) async{
    try{
      await productDataSource.addProduct(product);
      return const Right(unit);
    }catch(e, stackTrace){
      final message =  handleError(e, stackTrace);
      return Left(message);
    }
  }

  @override
  Future<Either<String, List<Product>>> getProducts() async{
   try{
      final products = await productDataSource.getProducts();
      print("products from repo $products");
      return Right(products);
   }catch(e, stackTrace){
      final message =  handleError(e, stackTrace);
      return Left(message);
   }
  }

  @override
  Future<Either<String, Unit>> updateProduct(Product product) async{
    try{
      await productDataSource.updateProduct(product);
      return const Right(unit);
    }catch(e, stackTrace){
      final message =  handleError(e, stackTrace);
      return Left(message);
    }
  }

  @override
  Future<Either<String, Unit>> deleteProduct(String id) async{
    try{
      await productDataSource.deleteProduct(id);
      return const Right(unit);
    }catch(e, stackTrace){
      final message = handleError(e, stackTrace);
      return Left(message);
    }
  }
  
  @override
  Stream<Either<String, Map<String, dynamic>>> dailyStats() async* {
    try {
       yield* productDataSource.dailyStats().map((stats) => Right(stats));
    } catch (e, stackTrace) {
      final message = handleError(e, stackTrace);
      yield Left(message);
    }
  }
  
  @override
  Future<Either<String, Unit>> sellProduct({
    required int productId,
    required int quantitySold,
    required double sellingPrice,
  }) async {
    try {
      await productDataSource.sellProduct(
        productId: productId,
        quantitySold: quantitySold,
        sellingPrice: sellingPrice,
      );
      return const Right(unit);
    } catch (e, stackTrace) {
      final message = handleError(e, stackTrace);
      return Left(message);
    }
  }
  
  @override
  Stream<Either<String, List<Product>>> getSoldProducts() async* {
    try {
      yield* productDataSource.getSoldProducts().map((products) => Right(products));
    } catch (e, stackTrace) {
      final message = handleError(e, stackTrace);
      yield Left(message);
    }
  }

  // get monthly stats with month
  @override
  Future<Either<String, Map<String, dynamic>>> monthlyStats(int month) async {
    try {
      final stats = await productDataSource.monthlyStats(month);
      return Right(stats);
    } catch (e, stackTrace) {
      final message = handleError(e, stackTrace);
      return Left(message);
    }
  }

  @override
  Future<Either<String, List<Product>>> mostSoldProducts(int month) async {
    try {
      final products = await productDataSource.mostSoldProducts(month);
      return Right(products);
    } catch (e, stackTrace) {
      final message = handleError(e, stackTrace);
      return Left(message);
    }
  }

  @override
  Future<Either<String, Map<String, dynamic>>> categoryPerformance(int month) async{
    try {
      final performance = await productDataSource.categoryPerformance(month);
      return Right(performance);
    } catch (e, stackTrace) {
      final message = handleError(e, stackTrace);
      return Left(message);
    }
  }

  // get product by id
  @override
  Future<Either<String, Product?>> getProductById(String id) async {
    try {
      final product = await productDataSource.getProductById(id);
      return Right(product);
    } catch (e, stackTrace) {
      final message = handleError(e, stackTrace);
      return Left(message);
    }
  }

}