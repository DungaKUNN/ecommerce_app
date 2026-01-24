import 'package:flutter/material.dart';
import 'data/checkout_service.dart';
import '../../core/storage/secure_storage.dart';
import '../../core/network/api_client.dart';
import 'dart:convert';

class ShippingMethod {
  final int id;
  final String name;
  final double cost;

  const ShippingMethod({
    required this.id,
    required this.name,
    required this.cost,
  });
}

class OrderDraft {
  final String orderNumber;
  final double subtotal;
  final double shippingCost;
  final double discountTotal;
  final double total;

  final Map<String, dynamic> address;
  final ShippingMethod shipping;

  final List<Map> items;

  OrderDraft({
    required this.orderNumber,
    required this.subtotal,
    required this.shippingCost,
    required this.discountTotal,
    required this.total,
    required this.address,
    required this.shipping,
    required this.items,
  });
}

class CheckoutController extends ChangeNotifier {
  // Dirección
  final Map<String, dynamic> address = {
    "address": "",
    "country": "Perú",
    "postal_code": "",
  };

  String? department;
  String? district;
  String? province;

  // Envíos
  final List<ShippingMethod> shippingMethods = const [
    ShippingMethod(id: 1, name: "Envío estándar (2-3 días)", cost: 10.0),
    ShippingMethod(id: 2, name: "Envío express (24h)", cost: 18.0),
    ShippingMethod(id: 3, name: "Recojo en tienda", cost: 0.0),
  ];

  ShippingMethod? selectedShipping;

  // Cupón
  String couponCode = "";
  double discountTotal = 0;

  // ======================
  // CLIENTE
  // ======================

  final Map<String, dynamic> customer = {
    "name": "",
    "lastname": "",
    "phone": "",
    "email": "",
  };

  void setCustomerField(String key, String value) {
    if (customer[key] == value) return;
    customer[key] = value;
    notifyListeners();
  }

  bool get isCustomerValid {
    return customer["name"].toString().trim().isNotEmpty &&
        customer["lastname"].toString().trim().isNotEmpty &&
        customer["phone"].toString().trim().length >= 9 &&
        customer["email"].toString().contains("@");
  }

  bool get isStep1Valid {
    return isCustomerValid && isAddressValid && isShippingValid;
  }

  // ======================
  // SETTERS
  // ======================

  void setAddressField(String key, String value) {
    address[key] = value;
    notifyListeners();
  }

  void setDepartment(String value) {
    department = value;
    district = null;
    notifyListeners();
  }

  void setProvince(String value) {
    province = value;
    district = null;
    notifyListeners();
  }

  void setDistrict(String value) {
    district = value;
    notifyListeners();
  }

  void selectShipping(ShippingMethod method) {
    selectedShipping = method;
    notifyListeners();
  }

  void setCoupon(String value) {
    couponCode = value.trim();
    notifyListeners();
  }

  void applyCoupon(double subtotal) {
    if (couponCode.toUpperCase() == "PROMO10") {
      discountTotal = subtotal * 0.10;
    } else {
      discountTotal = 0;
    }
    notifyListeners();
  }

  // ======================
  // VALIDACIONES
  // ======================

  bool get isAddressValid {
    return address["address"].toString().trim().isNotEmpty &&
        department != null &&
        province != null &&
        district != null;
  }

  bool get isShippingValid => selectedShipping != null;

  // ======================
  // CÁLCULOS
  // ======================

  double subtotal(List<Map> cartItems) {
    return cartItems.fold(
      0,
      (sum, item) {
        final price = (item["price"] as num).toDouble();
        final qty = (item["quantity"] ?? 1) as int;
        return sum + (price * qty);
      },
    );
  }

  double total(List<Map> cartItems) {
    final sub = subtotal(cartItems);
    final ship = selectedShipping?.cost ?? 0;
    return (sub - discountTotal) + ship;
  }

  OrderDraft createOrderDraft(List<Map> cartItems) {
    final sub = subtotal(cartItems);
    final ship = selectedShipping ?? shippingMethods.first;
    final tot = (sub - discountTotal) + ship.cost;

    return OrderDraft(
      orderNumber: DateTime.now().millisecondsSinceEpoch.toString(),
      subtotal: sub,
      shippingCost: ship.cost,
      discountTotal: discountTotal,
      total: tot,
      address: {...address, "department": department, "district": district},
      shipping: ship,
      items: cartItems.map((e) => Map<String, dynamic>.from(e)).toList(),
    );
  }

  void reset() {
    address["address"] = "";
    address["country"] = "Perú";
    address["postal_code"] = "";
    department = null;
    district = null;
    selectedShipping = null;
    couponCode = "";
    discountTotal = 0;
    notifyListeners();
  }

  Future<Map<String, dynamic>> confirmOrder({
    required String token,
    required List<Map> cartItems,
  }) async {
    final response = await CheckoutService.createOrder(
      token: token,
      address: {
        "address": address["address"],
        "department": department,
        "district": district,
        "country": address["country"],
        "postal_code": address["postal_code"],
      },
      shippingMethodId: selectedShipping!.id,
      couponCode: couponCode.isEmpty ? null : couponCode,
      items: cartItems,
      customer: customer,
    );

    return response;
  }

  /// Inicializa pago Izipay (backend)
  Future<Map<String, dynamic>> initIzipayPayment({
    required double amount,
    required String orderId,
    required String email,
  }) async {
    final token = await SecureStorage.getToken();
    if (token == null) {
      throw Exception("Token no encontrado");
    }

    final response = await ApiClient.post("/payments/izipay/init", {
      "amount": amount,
      "order_id": orderId,
      "email": email,
    }, token: token);

    if (response.statusCode != 200) {
      throw Exception("Error al inicializar pago Izipay");
    }

    return jsonDecode(response.body);
  }
}
