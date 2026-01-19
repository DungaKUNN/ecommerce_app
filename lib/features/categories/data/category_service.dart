import 'dart:convert';
import '../../../core/network/api_client.dart';

class CategoryService {
  static Future<List<dynamic>> getCategories() async {
    final response = await ApiClient.get("/categories");

    if (response.statusCode != 200) {
      throw Exception("Error al obtener categorías");
    }

    return jsonDecode(response.body);
  }
}
