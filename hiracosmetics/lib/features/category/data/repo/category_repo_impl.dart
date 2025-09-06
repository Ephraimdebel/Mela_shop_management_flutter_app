import 'package:dartz/dartz.dart';
import 'package:hiracosmetics/features/category/data/data-source/category_data_source.dart';
import 'package:hiracosmetics/features/category/data/model/category_model.dart';
import 'package:hiracosmetics/features/category/domain/repositories/category_repo.dart';

class CategoryRepoImpl implements CategoryRepository{
  final CategoryDataSource _dataSource;

  CategoryRepoImpl(this._dataSource);

  @override
  Future<Either<String, Unit>> addCategory(String category) async{
    try{
      await _dataSource.addCategory(category);
      return const Right(unit);
    }catch(e){
      return Left("Error adding category: $e");
    }
  }

  @override
  Future<Either<String, Unit>> deleteCategory(int id) {
    // TODO: implement deleteCategory
    throw UnimplementedError();
  }

  @override
  Future<Either<String, List<CategoryModel>>> getCategories() async{
    try{
      final categories = await _dataSource.getCategories();
      return Right(categories);
    }catch(e){
      return Left("Error fetching categories: $e");
    }
  }

  @override
  Future<Either<String, CategoryModel?>> getCategoryById(int id) {
    // TODO: implement getCategoryById
    throw UnimplementedError();
  }

  @override
  Future<Either<String, Unit>> updateCategory(String category, int id) async {
    try {
      await _dataSource.updateCategory(category, id);
      return const Right(unit);
    } catch (e) {
      return Left("Error updating category: $e");
    }
  }
}