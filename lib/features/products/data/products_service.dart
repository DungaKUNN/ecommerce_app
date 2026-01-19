import 'dart:convert';
import '../../../core/network/api_client.dart';

class ProductService {
  static Future<List<dynamic>> getProducts({int? categoryId}) async {
    final endpoint =
        categoryId != null ? "/products?categoryId=$categoryId" : "/products";

    final response = await ApiClient.get(endpoint);

    if (response.statusCode != 200) {
      throw Exception("Error al obtener productos");
    }

    return jsonDecode(response.body);
  }
}
