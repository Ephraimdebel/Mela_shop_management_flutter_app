import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
// import 'package:hiracosmetics/features/category/data/model/category_model.dart';
// import 'package:hiracosmetics/core/enums/category.dart';

part 'product.freezed.dart';
// part 'product.g.dart';

@freezed
class Product with _$Product {
  const factory Product({
    required int? id,
    required String name,
    required double price,
    required double buyPrice,
    required int quantity,
    required int soldQuantity,
    required bool isSaled,
    required int categoryId,
    String? type,
    DateTime? createdAt,
    DateTime? saledAt,
  }) = _Product;

  // No _$ProductFromJson usage here since we're handling Timestamps manually
  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] as int?,
      name: json['name'] as String,
      // Backend sends price as String ("200.00") → parse to double
      price: double.tryParse(json['price'].toString()) ?? 0.0,
      buyPrice: double.tryParse(json['buy_price'].toString()) ?? 0.0,
      quantity: int.tryParse(json['quantity'].toString()) ?? 0,
      soldQuantity: int.tryParse(json['sold_quantity'].toString()) ?? 0,
      // Backend sends 0/1 → convert to bool
      isSaled: (json['is_saled'] == 1),
      categoryId: json['category_id'] as int,
      type: json['type'] as String?,
      // Backend sends ISO8601 string → parse to DateTime
      createdAt:
          json['createdAt'] != null
              ? DateTime.tryParse(json['createdAt'])
              : null,
      saledAt:
          json['saledAt'] != null ? DateTime.tryParse(json['saledAt']) : null,
    );
  }
}

extension ProductX on Product {
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'buyPrice': buyPrice,
      'quantity': quantity,
      'soldQuantity': soldQuantity,
      'isSaled': isSaled,
      'categoryId': categoryId,
      'type': type,
      'createdAt': createdAt?.toIso8601String(), // ISO8601 string
      'saledAt': saledAt?.toIso8601String(),
    };
  }
}
