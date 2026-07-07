import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class ApiClient {
  late final Dio dio;
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  ApiClient() {
    dio = Dio(
      BaseOptions(
        baseUrl: "https://notes-backend-1018160748972.asia-south1.run.app",
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 13),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          if (options.path.contains('/auth/login')) {
            print(
              "🔑 SECURITY INTERCEPTOR: Unlocked route detected [${options.path}]. Bypassing auth token lookup.",
            );

            print(
              "PIPELINE INITIALIZED: [${options.method}] -> Target URI: ${options.baseUrl}${options.path}",
            );
            print("HEADERS SENT OUT TO SERVER: ${options.headers}");

            return handler.next(options);
          }

          String? token =
              await _secureStorage.read(key: 'auth_token') ??
              await _secureStorage.read(key: 'token') ??
              await _secureStorage.read(key: 'accessToken');

          if (token != null && token.isNotEmpty) {
            options.headers[HttpHeaders.authorizationHeader] = 'Bearer $token';
            print(
              "🔑 SECURITY INTERCEPTOR: Authenticated token appended successfully to secure endpoint.",
            );
          } else {
            print(
              "⚠️ SECURITY INTERCEPTOR WARNING: No secure auth token found in flash memory storage.",
            );
          }

          print(
            "PIPELINE INITIALIZED: [${options.method}] -> Target URI: ${options.baseUrl}${options.path}",
          );
          print("HEADERS SENT OUT TO SERVER: ${options.headers}");

          return handler.next(options);
        },
        onError: (DioException e, handler) {
          print(
            "BACKEND ERROR REJECTION RESULT [${e.response?.statusCode}]: ${e.response?.data}",
          );
          return handler.next(e);
        },
      ),
    );
  }
}
