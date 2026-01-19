import 'dart:convert';
import '../../core/network/api_client.dart';
import '../../core/storage/secure_storage.dart';
import '../../core/config/env.dart';
import 'dart:io';
import 'package:http/http.dart' as http;

class ProfileService {
  static Future<Map<String, dynamic>> getProfile() async {
    final token = await SecureStorage.readToken();

    if (token == null) {
      throw Exception("Token no encontrado");
    }

    final response = await ApiClient.get("/profile/me", token: token);

    if (response.statusCode != 200) {
      throw Exception("Error al obtener perfil");
    }

    return jsonDecode(response.body);
  }

  static Future<void> updateProfile(Map<String, dynamic> data) async {
    final token = await SecureStorage.readToken();

    if (token == null) {
      throw Exception("Token no encontrado");
    }

    final response = await ApiClient.put("/profile/me", data, token: token);

    if (response.statusCode != 200) {
      throw Exception("Error ${response.statusCode}: ${response.body}");
    }
  }

  static Future<void> uploadAvatar(File image) async {
    final token = await SecureStorage.readToken();

    if (token == null) {
      throw Exception("Token no encontrado");
    }

    final uri = Uri.parse("${Env.apiBaseUrl}/profile/avatar");

    final request = http.MultipartRequest("POST", uri);

    request.headers["Authorization"] = "Bearer $token";

    request.files.add(await http.MultipartFile.fromPath("avatar", image.path));

    final response = await request.send();

    if (response.statusCode != 200) {
      throw Exception("Error al subir avatar");
    }
  }

  static Future<void> changePassword(String current, String next) async {
    final token = await SecureStorage.readToken();

    final response = await ApiClient.put("/profile/change-password", {
      "current_password": current,
      "new_password": next,
    }, token: token);

    if (response.statusCode != 200) {
      throw Exception(response.body);
    }
  }

  static Future<void> deleteAccount(String password) async {
    final token = await SecureStorage.readToken();

    final response = await ApiClient.delete("/profile", {
      "password": password,
    }, token: token);

    if (response.statusCode != 200) {
      throw Exception(response.body);
    }
  }
}
