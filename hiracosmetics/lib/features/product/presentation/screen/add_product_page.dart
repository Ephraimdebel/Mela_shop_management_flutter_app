import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hiracosmetics/features/category/data/model/category_model.dart';
import 'package:hiracosmetics/features/category/presentation/category/category_provider.dart';
// import 'package:hiracosmetics/features/product/data/models/product.dart';
import 'package:hiracosmetics/features/product/presentation/provider/product_provider.dart';
// import 'package:uuid/uuid.dart';

// Provider for the selected category
final selectedCategoryProvider = StateProvider<CategoryModel?>((ref) => null);

// // Provider for the product list (simplified)
// final productListProvider = StateNotifierProvider<ProductListNotifier, List<Product>>(
//   (ref) => ProductListNotifier(),
// );

// class ProductListNotifier extends StateNotifier<List<Product>> {
//   ProductListNotifier() : super([]);

//   void addProduct(Product product) {
//     state = [...state, product];
//   }
// }

// fetch categories

class AddProductPage extends ConsumerStatefulWidget {
  const AddProductPage({super.key});

  @override
  ConsumerState<AddProductPage> createState() => _AddProductPageState();
}

class _AddProductPageState extends ConsumerState<AddProductPage> {
  late TextEditingController _nameController;
  late TextEditingController _priceController;
  late TextEditingController _quantityController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _priceController = TextEditingController();
    _quantityController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  void _addProduct() {
    final name = _nameController.text.trim();
    final buyPrice = double.tryParse(_priceController.text.trim());
    final quantity = int.tryParse(_quantityController.text.trim());
    final category = ref.read(selectedCategoryProvider);

    if (name.isEmpty ||
        category == null ||
        buyPrice == null ||
        quantity == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all required fields')),
      );
      return;
    }

    ref
        .read(productNotifierProvider.notifier)
        .addProduct(name, buyPrice, category.id!, category.name!, quantity);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Product added successfully!')),
    );

    // Clear inputs
    _nameController.clear();
    _priceController.clear();
    _quantityController.clear();
    ref.read(selectedCategoryProvider.notifier).state = null;
  }

  @override
  Widget build(BuildContext context) {
    final selectedCategory = ref.watch(selectedCategoryProvider);
    final categories = ref.watch(categoryNotifierProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Add Product')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Product Name *'),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _priceController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Cost Price *'),
              ),
              const SizedBox(height: 16),
              const Text('Category *'),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children:
                    categories.map((cat) {
                      final isSelected = cat.id == selectedCategory?.id;
                      return ChoiceChip(
                        label: Text(cat.name!),
                        selected: isSelected,
                        onSelected: (_) {
                          ref.read(selectedCategoryProvider.notifier).state =
                              cat;
                        },
                      );
                    }).toList(),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _quantityController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Initial Quantity *',
                ),
              ),
              // const Spacer(),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _addProduct,
                  child: Text(
                    'Add Product',
                    style: TextStyle(
                      color: Theme.of(context).textTheme.bodyMedium?.color,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
