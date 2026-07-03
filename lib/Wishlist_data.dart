import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

// Global lists
List<Map<String, dynamic>> wishlistItems = [];
List<Map<String, dynamic>> cartItems = [];

// Wishlist storage
class WishlistStorage {
  static const String key = "wishlist_items";

  static Future<void> loadWishlist() async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString(key);
    if (data != null) {
      final List decoded = jsonDecode(data);
      wishlistItems = decoded.map((e) => Map<String, dynamic>.from(e)).toList();
    } else {
      wishlistItems = [];
    }
  }

  static Future<void> saveWishlist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, jsonEncode(wishlistItems));
  }

  static Future<void> addToWishlist(Map<String, dynamic> item) async {
    final exists = wishlistItems.any((e) => e["name"] == item["name"]);
    if (!exists) {
      wishlistItems.add(item);
      await saveWishlist();
    }
  }

  static Future<void> removeFromWishlist(String name) async {
    wishlistItems.removeWhere((e) => e["name"] == name);
    await saveWishlist();
  }

  static Future<void> clearWishlist() async {
    wishlistItems.clear();
    await saveWishlist();
  }
}

// Cart storage
class CartStorage {
  static const String key = "cart_items";

  static Future<void> loadCart() async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString(key);
    if (data != null) {
      final List decoded = jsonDecode(data);
      cartItems = decoded.map((e) => Map<String, dynamic>.from(e)).toList();
    } else {
      cartItems = [];
    }
  }

  static Future<void> saveCart() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, jsonEncode(cartItems));
  }

  static Future<void> addToCart(Map<String, dynamic> item) async {
    final index = cartItems.indexWhere((e) => e["name"] == item["name"]);
    if (index != -1) {
      cartItems[index]["quantity"] += 1;
    } else {
      final cartItem = Map<String, dynamic>.from(item);
      cartItem["quantity"] = 1;
      cartItems.add(cartItem);
    }
    await saveCart();
  }

  static Future<void> clearCart() async {
    cartItems.clear();
    await saveCart();
  }
}
