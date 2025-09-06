import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hiracosmetics/features/category/presentation/category/category_provider.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

class AddCategoryDialog extends HookConsumerWidget {
  const AddCategoryDialog({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final formKey = useMemoized(() => GlobalKey<FormState>());
    final categoryName = useTextEditingController();

    String? validateCategoryName(String? value) {
      if (value == null || value.isEmpty) {
        return 'Category name is required';
      }
      //category should be string
      if (double.tryParse(categoryName.text) != null) {
        return 'Category name cannot be a number';
      }
      return null;
    }

    void submit() {
      if (formKey.currentState?.validate() ?? false) {
        ref
            .read(categoryNotifierProvider.notifier)
            .addCategory(categoryName.text);
        Navigator.of(context).pop();
        // succeess scaffold message
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Category added successfully')),
        );
      }
    }

    return AlertDialog(
      title: const Text('Sell Product'),
      content: Form(
        key: formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: categoryName,
              decoration: const InputDecoration(labelText: 'Category Name'),
              validator: validateCategoryName,
            ),

            const SizedBox(height: 2),
            // DropdownButtonFormField<WorkoutType>(
            //   value: selectedType.value,
            //   onChanged: (value) {
            //     if (value != null) {
            //       selectedType.value = value;
            //     }
            //   },
            //   items: const [
            //     DropdownMenuItem(
            //       value: WorkoutType.upperBody,
            //       child: Text('Upper Body'),
            //     ),
            //     DropdownMenuItem(
            //       value: WorkoutType.lowerBody,
            //       child: Text('Lower Body'),
            //     ),
            //   ],
            // ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        TextButton(onPressed: submit, child: const Text('Add')),
      ],
    );
  }
}
