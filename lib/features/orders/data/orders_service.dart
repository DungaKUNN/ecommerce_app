import 'dart:convert';
import '../../../core/network/api_client.dart';

class OrdersService {
  static Future<List<dynamic>> getMyOrders(String token) async {
    final response = await ApiClient.get("/orders", token: token);

    if (response.statusCode >= 400) {
      final data = jsonDecode(response.body);
      throw Exception(data['message'] ?? "Error al obtener pedidos");
    }

    return jsonDecode(response.body);
  }

  static Future<String> getOrderStatus({
    required String token,
    required String orderNumber,
  }) async {
    final response = await ApiClient.get(
      '/orders/status/$orderNumber',
      token: token,
    );

    if (response.statusCode >= 400) {
      final data = jsonDecode(response.body);
      throw Exception(data['message'] ?? "Error obteniendo estado de la orden");
    }

    final data = jsonDecode(response.body);
    return data['status'];
  }
}
