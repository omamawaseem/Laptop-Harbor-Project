import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../Wishlist_data.dart';
import '../utils/StorageHelper.dart';
import 'HomePage.dart';

class BrandProductsPage extends StatelessWidget {
  final String brandName;
  final Color brown = const Color(0xFF603813);

  BrandProductsPage({super.key, required this.brandName});

  void addToCart(BuildContext context, Map<String, dynamic> product) {
    int index = wishlistItems.indexWhere((e) => e["name"] == product["name"]);
    if (index != -1) {
      wishlistItems[index]["quantity"] += 1;
    } else {
      wishlistItems.add({
        "name": product["name"],
        "price": product["price"],
        "image": product["image"],
        "quantity": 1
      });
    }

    StorageHelper.saveList(StorageHelper.cartKey, wishlistItems);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("${product["name"]} added to cart")),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(brandName)),
      body: StreamBuilder(
        stream: FirebaseFirestore.instance
            .collection("products")
            .where("category", isEqualTo: brandName)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final products = snapshot.data!.docs
              .map((doc) => doc.data() as Map<String, dynamic>)
              .toList();

          if (products.isEmpty) {
            return Center(child: Text("No products found in $brandName"));
          }

          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 0.72,
            ),
            itemCount: products.length,
            itemBuilder: (context, index) {
              final product = products[index];
              return ProductCard(
                product: product,
                brown: brown,
                onWishlistTap: () {
                  final exists = wishlistItems.any(
                        (e) => e["name"] == product["name"],
                  );
                  if (exists) {
                    wishlistItems.removeWhere(
                            (e) => e["name"] == product["name"]);
                  } else {
                    wishlistItems.add(product);
                  }
                  StorageHelper.saveList(
                      StorageHelper.wishlistKey, wishlistItems);
                },
                onAddToCart: () => addToCart(context, product),
              );
            },
          );
        },
      ),
    );
  }
}
