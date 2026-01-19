import 'package:flutter/material.dart';
import '../../core/storage/secure_storage.dart';
import 'data/orders_service.dart';

class OrdersController extends ChangeNotifier {
  bool loading = false;
  List orders = [];

  Future<void> loadOrders() async {
    loading = true;
    notifyListeners();

    final token = await SecureStorage.getToken();
    if (token == null) {
      loading = false;
      notifyListeners();
      throw Exception("Sesión expirada");
    }

    orders = await OrdersService.getMyOrders(token);

    loading = false;
    notifyListeners();
  }
}
