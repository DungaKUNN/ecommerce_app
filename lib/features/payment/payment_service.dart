import 'dart:convert';
import '../../core/network/api_client.dart';
import '../../core/storage/secure_storage.dart';

class PaymentService {
  static Future<Map<String, dynamic>> initIzipay(
    double amount,
    String orderId,
    String email,
  ) async {
    final token = await SecureStorage.readToken();
    if (token == null) throw Exception("Token no encontrado");

    final response = await ApiClient.post("/payments/izipay/init", {
      "amount": amount,
      "orderId": orderId,
      "email": email,
    }, token: token);

    if (response.statusCode != 200) {
      throw Exception("Error al iniciar Izipay");
    }

    return jsonDecode(response.body);
  }
}
