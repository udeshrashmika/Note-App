import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:dio/dio.dart';
import '../network/api_client.dart';
import '../network/api_endpoints.dart';

class AuthRepository {
  final ApiClient _apiClient;
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;

  AuthRepository(this._apiClient);

  Future<void> init() async {
    try {
      await _googleSignIn.initialize(
        serverClientId:
            '1018160748972-6e23hopue4u0afvt4rmn0prc4kmacqei.apps.googleusercontent.com',
        clientId:
            '1018160748972-6e23hopue4u0afvt4rmn0prc4kmacqei.apps.googleusercontent.com',
      );
    } catch (e) {
      print("Google Sign In Initialization Error: $e");
    }
  }

  Future<bool> loginWithGoogle() async {
    try {
      await init();

      final GoogleSignInAccount? googleUser = await _googleSignIn
          .authenticate();

      if (googleUser == null) {
        return false;
      }

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;
      final String? idToken = googleAuth.idToken;

      if (idToken == null) {
        throw Exception("Failed to retrieve Google ID Token.");
      }

      final response = await _apiClient.dio.post(
        ApiEndpoints.login,
        data: {'token': idToken},
        options: Options(headers: {'Authorization': 'Bearer $idToken'}),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final String? sessionToken =
            response.data['token'] ?? response.data['access_token'];

        if (sessionToken != null) {
          await _secureStorage.write(key: 'auth_token', value: sessionToken);
          return true;
        }
      }
      return false;
    } catch (e) {
      print("Authentication Error: $e");

      if (e.toString().contains("No credential available") ||
          e.toString().contains("Status: 10") ||
          e.toString().contains("unknownError")) {
        throw Exception(
          "AUTHENTICATION ERROR: No Google Account found or synced on this device.\n"
          "Please verify that your physical phone is logged into a valid Google Account "
          "inside the system settings and try again!",
        );
      }
      rethrow;
    }
  }

  Future<bool> isAuthenticated() async {
    final token = await _secureStorage.read(key: 'auth_token');
    return token != null;
  }

  Future<void> logout() async {
    try {
      await _googleSignIn.signOut();
    } catch (_) {}
    await _secureStorage.delete(key: 'auth_token');
  }
}
