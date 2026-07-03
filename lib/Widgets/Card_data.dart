import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

List<Map<String, dynamic>> cartItems = [];

class CartStorage {
  static const _key = "cart";

  static Future<void> saveCart() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(cartItems));
  }

  static Future<void> loadCart() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_key);
    if (data != null) {
      final List decoded = jsonDecode(data);
      cartItems = decoded.map((e) => Map<String, dynamic>.from(e)).toList();
    } else {
      cartItems = [];
    }
  }

  static Future<void> addToCart(Map<String, dynamic> product) async {
    final index = cartItems.indexWhere((item) => item["name"] == product["name"]);

    if (index != -1) {
      cartItems[index]["quantity"] += 1;
    } else {
      final newItem = Map<String, dynamic>.from(product);
      newItem["quantity"] = 1;
      cartItems.add(newItem);
    }

    await saveCart();
  }
}
