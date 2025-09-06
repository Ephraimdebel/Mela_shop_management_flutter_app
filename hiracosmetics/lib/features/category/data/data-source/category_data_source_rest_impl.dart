import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hiracosmetics/core/extensions/better_client.dart';
import 'package:hiracosmetics/features/category/data/data-source/category_data_source.dart';
import 'package:hiracosmetics/features/category/data/model/category_model.dart';
// import 'package:hiracosmetics/features/category/domain/entities/category.dart';

class CategoryDataSourceRestImpl implements CategoryDataSource{
  final Ref _ref;

  CategoryDataSourceRestImpl(this._ref);

  @override
  Future<void> addCategory(String name) async{
    try{
      final dio = await _ref.getBetterDio();
      await dio.post('/categories', data: {"name": name});
    }catch(e){
      print("Error adding category: $e");
      throw Exception("Error adding category: $e");
    }

  }

  @override
  Future<void> deleteCategory(int id) {
    // TODO: implement deleteCategory
    throw UnimplementedError();
  }

@override
Future<List<CategoryModel>> getCategories() async {
  try {
    final dio = await _ref.getBetterDio();
    final response = await dio.get('/categories');

    // Debug print to confirm structure
    print("Raw response: ${response.data}");

    // If API wraps the list inside "data"
    final List<dynamic> list = response.data is List
        ? response.data
        : response.data['data'];

    final categories = list
        .map((item) => CategoryModel.fromJson(item as Map<String, dynamic>))
        .toList();

    return categories;
  } catch (e) {
    print("Error fetching categories: $e");
    throw Exception("Error fetching categories: $e");
  }
}


  @override
  Future<CategoryModel?> getCategoryById(int id) {
    // TODO: implement getCategoryById
    throw UnimplementedError();
  }

  @override
  Future<void> updateCategory(String name, int id) {
    // TODO: implement updateCategory
    throw UnimplementedError();
  }
}