import 'dart:convert';
import '../../../core/network/api_client.dart';

class CheckoutService {
  static Future<Map<String, dynamic>> createOrder({
    required String token,
    required Map<String, dynamic> address,
    required int shippingMethodId,
    String? couponCode,
    required List<Map> items,
    required Map<String, dynamic> customer,
  }) async {
    final body = {
      "address": address,
      "shippingMethodId": shippingMethodId,
      "couponCode": couponCode,
      "items":
          items
              .map(
                (e) => {"product_id": e["id"], "quantity": e["quantity"] ?? 1},
              )
              .toList(),
      "customer": customer,
    };

    final response = await ApiClient.post("/orders", body, token: token);

    if (response.statusCode < 200 || response.statusCode >= 300) {
      print("❌ ORDER STATUS: ${response.statusCode}");
      print("❌ ORDER BODY: ${response.body}");
      throw Exception(response.body);
    }

    return jsonDecode(response.body);
  }
}
