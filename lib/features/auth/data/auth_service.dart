import 'dart:convert';
import '../../../core/network/api_client.dart';

class AuthService {
  // ------------------
  // LOGIN
  // ------------------
  static Future<String> login({
    required String email,
    required String password,
  }) async {
    final response = await ApiClient.post("/auth/login", {
      "email": email,
      "password": password,
    });

    if (response.statusCode != 200) {
      throw Exception("Login failed");
    }

    final data = jsonDecode(response.body);
    return data["token"];
  }

  // ------------------
  // REGISTER
  // ------------------
  static Future<void> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) async {
    final response = await ApiClient.post("/auth/register", {
      "first_name": firstName,
      "last_name": lastName,
      "email": email,
      "password": password,
    });

    if (response.statusCode != 201) {
      throw Exception("Register failed");
    }
  }

  // ------------------
  // FORGOT PASSWORD
  // ------------------
  static Future<void> forgotPassword(String email) async {
    final response = await ApiClient.post("/auth/forgot-password", {
      "email": email,
    });

    if (response.statusCode != 200) {
      throw Exception("Error al solicitar restablecimiento");
    }
  }

  // ------------------
  // RESET PASSWORD
  // ------------------
  static Future<void> resetPassword({
    required String token,
    required String password,
  }) async {
    final response = await ApiClient.post("/auth/reset-password", {
      "token": token,
      "password": password,
    });

    if (response.statusCode != 200) {
      throw Exception("Error al cambiar contraseña");
    }
  }
}
