import 'package:dartz/dartz.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hiracosmetics/features/category/data/data-source/category_data_source.dart';
import 'package:hiracosmetics/features/category/data/model/category_model.dart';
import 'package:hiracosmetics/features/category/data/repo/category_repo_impl.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
part 'category_repo.g.dart';
@Riverpod(keepAlive: true)
CategoryRepository categoryRepository(Ref ref){
  return CategoryRepoImpl(ref.read(categoryDataSourceProvider));
}

abstract class CategoryRepository {
  Future<Either<String, List<CategoryModel>>> getCategories();
  Future<Either<String, CategoryModel?>> getCategoryById(int id);
  Future<Either<String, Unit>> addCategory(String category);
  Future<Either<String, Unit>> updateCategory(String category, int id);
  Future<Either<String, Unit>> deleteCategory(int id);
}
