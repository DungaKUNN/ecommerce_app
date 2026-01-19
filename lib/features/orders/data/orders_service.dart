import 'dart:convert';
import '../../../core/network/api_client.dart';

class OrdersService {
  static Future<List<dynamic>> getMyOrders(String token) async {
    final response = await ApiClient.get("/orders", token: token);

    if (response.statusCode != 200) {
      throw Exception("Error al obtener pedidos");
    }

    return jsonDecode(response.body);
  }
}
