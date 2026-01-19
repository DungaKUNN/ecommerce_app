import 'package:flutter/material.dart';
import 'data/checkout_service.dart';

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
        district != null;
  }

  bool get isShippingValid => selectedShipping != null;

  // ======================
  // CÁLCULOS
  // ======================

  double subtotal(List<Map> cartItems) {
    return cartItems.fold(
      0,
      (sum, item) => sum + ((item["price"] as num).toDouble()),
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
    print("🚀 ENVIANDO ORDER");
    print("TOKEN: $token");
    print("ITEMS: $cartItems");
    print("ADDRESS: $address");
    print("SHIPPING: ${selectedShipping!.id}");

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
    );

    print("✅ RESPUESTA BACKEND: $response");

    return response;
  }
}
