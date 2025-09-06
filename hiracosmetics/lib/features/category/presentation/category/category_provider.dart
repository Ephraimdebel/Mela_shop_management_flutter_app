import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hiracosmetics/features/category/data/model/category_model.dart';
import 'package:hiracosmetics/features/category/domain/repositories/category_repo.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'category_provider.g.dart';

@riverpod
class CategoryNotifier extends _$CategoryNotifier {
  @override
  List<CategoryModel> build() {
    _loadCategories();
    return [];
  }

  Future<void> _loadCategories() async {
    final result = await ref.read(categoryRepositoryProvider).getCategories();
    result.fold(
      (error) {
        print('Failed to load categories: $error');
        // Assuming your state is List<CategoryModel>, you can't store error here directly
        // You should switch to AsyncValue<List<CategoryModel>> instead.
      },
      (categories) {
        state = categories;
      },
    );
  }

  Future<void> addCategory(String category) async {
    final result = await ref.read(categoryRepositoryProvider).addCategory(category);
    result.fold(
      (error) {
        // handle error
        print('Failed to add category: $error');
      },
      (success) {
        _loadCategories(); // reload categories after add
      },
    );
  }
}
