import 'dart:convert';
import 'package:flutter/material.dart';

class FavoritesController extends ChangeNotifier {
  final Map<String, Map<String, dynamic>> _items = {};

  List<Map<String, dynamic>> get items => _items.values.toList();

  bool isFavorite(dynamic productId) {
    final id = productId.toString();
    return _items.containsKey(id);
  }

  void toggle(Map product) {
    final id = product["id"].toString();

    if (_items.containsKey(id)) {
      _items.remove(id);
    } else {
      // guardamos el producto completo (simple y práctico)
      _items[id] = jsonDecode(jsonEncode(product));
    }
    notifyListeners();
  }

  void removeById(dynamic productId) {
    _items.remove(productId.toString());
    notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }
}
