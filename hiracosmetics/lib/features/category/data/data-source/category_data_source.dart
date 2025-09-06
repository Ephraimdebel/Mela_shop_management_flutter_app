import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hiracosmetics/features/category/data/data-source/category_data_source_rest_impl.dart';
import 'package:hiracosmetics/features/category/data/model/category_model.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
part 'category_data_source.g.dart';

@Riverpod(keepAlive: true)
CategoryDataSource categoryDataSource(Ref ref) {
  return CategoryDataSourceRestImpl(ref);
}


abstract class CategoryDataSource {
  Future<List<CategoryModel>> getCategories();
  Future<CategoryModel?> getCategoryById(int id);
  Future<void> addCategory(String category);
  Future<void> updateCategory(String category, int id);
  Future<void> deleteCategory(int id);
}
