import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hiracosmetics/core/extensions/better_client.dart';
import 'package:hiracosmetics/features/auth/data/data-source/auth_data_source.dart';
import 'package:hiracosmetics/features/auth/data/user/user.dart';
import 'package:hiracosmetics/features/auth/domain/entities/user.dart';
import 'package:hiracosmetics/core/storage/secure_storage.dart';
import 'package:hiracosmetics/features/category/presentation/category/category_provider.dart';
import 'package:hiracosmetics/features/product/presentation/provider/product_provider.dart';
import 'package:hiracosmetics/features/product/presentation/screen/sold_products.dart';

class RestAuthDataSource implements AuthDataSource {
  final Ref _ref;

  RestAuthDataSource(this._ref);

  @override
  Future<UserModel> getSignedInUser() async {
    try {
      final dio = await _ref.getBetterDio();

      final response = await dio.get("/auth/me");
      if (response.data != null) {
        return UserModel.fromJson(response.data);
      } else {
        throw Exception("Failed to get signed in user");
      }
    } catch (e) {
      throw Exception("Error fetching signed in user: $e");
    }
  }

  @override
  Future<void> signInWithEmailAndPassword(String email, String password) async {
    try {
      final dio = await _ref.getBetterDio();
      // print("email $email, password $password");
      final response = await dio.post(
        "/auth/login",
        data: {"email": email, "password": password},
      );
      // print("response $response.data");
      if (response.data["token"] != null) {
        await SecureStorage.saveToken(response.data["token"]);
      } else {
        throw Exception("Invalid login response");
      }
    } catch (e) {
      print('Error signing in: $e');
      throw Exception("Error signing in: $e");
    }
  }

  @override
  Future<void> signOut() async {
    try {
      // final dio = await _ref.getBetterDio();
      // await dio.post("/auth/logout");
      await SecureStorage.clearToken();
      _ref.invalidate(productNotifierProvider);
      _ref.invalidate(soldProductsProvider);
      _ref.invalidate(categoryNotifierProvider);
    } catch (e) {
      throw Exception("Error signing out: $e");
    }
  }

  @override
  Future<void> signUp(User user) async {
    try {
      final dio = await _ref.getBetterDio();

      final response = await dio.post(
        "/auth/signup",
        data: {
          "email": user.email,
          "password": user.password,
          "username": user.name,
        },
      );

      if (response.data["token"] != null) {
        await SecureStorage.saveToken(response.data["token"]);
      } else {
        throw Exception("Invalid signup response");
      }
    } catch (e) {
      // print('Error signing up: $e');
      throw Exception("Error signing up: $e");
    }
  }
}
