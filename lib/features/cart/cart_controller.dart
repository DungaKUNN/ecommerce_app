import 'dart:convert';
import 'package:flutter/material.dart';
import '../../core/storage/secure_storage.dart';

class CartController extends ChangeNotifier {
  final List<Map<String, dynamic>> _items = [];

  String _productId(Map product) {
    return product["id"]?.toString() ?? "";
  }

  List<Map<String, dynamic>> get items => _items;

  CartController() {
    load();
  }

  // ---------------------------
  // PERSISTENCIA
  // ---------------------------

  Future<void> load() async {
    final data = await SecureStorage.read("cart");

    if (data == null) return;

    final List decoded = jsonDecode(data);

    _items
      ..clear()
      ..addAll(
        decoded.map<Map<String, dynamic>>((e) {
          if (e == null) return {};

          final map = <String, dynamic>{};

          e.forEach((key, value) {
            map[key.toString()] = value;
          });

          map["quantity"] = (map["quantity"] ?? 1) as int;

          return map;
        }),
      );

    notifyListeners();
  }

  Future<void> _save() async {
    await SecureStorage.write("cart", jsonEncode(_items));
  }

  // ---------------------------
  // OPERACIONES
  // ---------------------------

  void add(Map product) {
    final id = _productId(product);

    final index = _items.indexWhere((p) => _productId(p) == id);

    if (index >= 0) {
      _items[index]["quantity"] += 1;
    } else {
      _items.add({
        ...product,
        "id": id, // 🔒 normalizado
        "quantity": 1,
      });
    }

    _save();
    notifyListeners();
  }

  void increase(Map product) {
    final id = _productId(product);

    final index = _items.indexWhere((p) => _productId(p) == id);

    if (index >= 0) {
      _items[index]["quantity"] += 1;
      _save();
      notifyListeners();
    }
  }

  void decrease(Map product) {
    final id = _productId(product);

    final index = _items.indexWhere((p) => _productId(p) == id);

    if (index >= 0) {
      if (_items[index]["quantity"] > 1) {
        _items[index]["quantity"] -= 1;
      } else {
        _items.removeAt(index);
      }
      _save();
      notifyListeners();
    }
  }

  void remove(Map product) {
    final id = _productId(product);

    _items.removeWhere((p) => _productId(p) == id);

    _save();
    notifyListeners();
  }

  void clear() {
    _items.clear();
    SecureStorage.delete("cart");
    notifyListeners();
  }

  // ---------------------------
  // TOTALES
  // ---------------------------

  double get total {
    return _items.fold(0.0, (sum, item) {
      if (item["price"] == null) return sum;

      final price = (item["price"] as num).toDouble();
      final qty = (item["quantity"] ?? 1) as int;

      return sum + price * qty;
    });
  }

  int get totalItems {
    return _items.fold(
      0,
      (sum, item) => sum + ((item["quantity"] ?? 1) as int),
    );
  }
}
