import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import 'package:hiracosmetics/core/storage/secure_storage.dart';

extension DebounceAndCancelDio on Ref {
  Future<Dio> getBetterDio() async {
    final token = await SecureStorage.getToken();

    final dio = Dio(
      BaseOptions(
        baseUrl: "http://192.168.0.103:5500/api",
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 30),
        sendTimeout: const Duration(seconds: 60),
        headers: {
          'Content-Type': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token', // 🔑 add token
        },
      ),
    );

    var disposed = false;

    onDispose(() {
      disposed = true;
      dio.close(force: true);
    });

    if (disposed) {
      throw Exception('Dio client disposed');
    }

    await Future.delayed(const Duration(milliseconds: 500));

    return dio;
  }
}
