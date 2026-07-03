import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:iconsax/iconsax.dart';
import 'package:pract25/Custom_Header.dart';
import 'package:pract25/data/WishList.dart';
import '../Wishlist_data.dart' hide CartStorage, cartItems;
import '../AddToCartPage.dart';
import '../Widgets/Card_data.dart';
import 'ProductDetailsPage.dart';

class ShopPage extends StatefulWidget {
  const ShopPage({super.key});

  @override
  State<ShopPage> createState() => _ShopPageState();
}

class _ShopPageState extends State<ShopPage> {
  @override
  void initState() {
    super.initState();
    Future.wait([CartStorage.loadCart(), WishlistStorage.loadWishlist()]).then((_) {
      setState(() {});
    });
  }

  void addToCart(Map<String, dynamic> product) async {
    await CartStorage.addToCart(product);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("${product["name"]} added to cart")),
    );
    setState(() {});
  }

  void toggleWishlist(Map<String, dynamic> product) async {
    final exists = wishlistItems.any((e) => e["name"] == product["name"]);
    if (exists) {
      await WishlistStorage.removeFromWishlist(product["name"]);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("${product["name"]} removed from wishlist")),
      );
    } else {
      await WishlistStorage.addToWishlist(product);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("${product["name"]} added to wishlist")),
      );
    }
    setState(() {});
  }

  bool isInWishlist(Map<String, dynamic> product) {
    return wishlistItems.any((e) => e["name"] == product["name"]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar:CustomAppBar(
      title: "Shop",
        showActionIcon: true
      ,
        actions: [
          Stack(
            children: [
              IconButton(
                icon: const Icon(Iconsax.shopping_cart),
                onPressed: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => AddToCartPage(cartItems: cartItems),
                    ),
                  );
                  setState(() {});
                },
              ),
              if (cartItems.isNotEmpty)
                Positioned(
                  right: 6,
                  top: 6,
                  child: CircleAvatar(
                    radius: 10,
                    backgroundColor: Colors.red,
                    child: Text(
                      cartItems.length.toString(),
                      style: const TextStyle(fontSize: 12, color: Colors.white),
                    ),
                  ),
                ),
            ],
          ),
          // Wishlist Icon
          Stack(
            children: [
              IconButton(
                icon: const Icon(Iconsax.heart),
                onPressed: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const Wishlist()),
                  );
                  setState(() {});
                },
              ),
              if (wishlistItems.isNotEmpty)
                Positioned(
                  right: 6,
                  top: 6,
                  child: CircleAvatar(
                    radius: 10,
                    backgroundColor: Colors.red,
                    child: Text(
                      wishlistItems.length.toString(),
                      style: const TextStyle(fontSize: 12, color: Colors.white),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection("products").snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final products = snapshot.data!.docs
              .map((doc) => doc.data() as Map<String, dynamic>)
              .toList();

          if (products.isEmpty) {
            return const Center(child: Text("No products available"));
          }

          return GridView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: products.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              childAspectRatio: 0.7,
            ),
            itemBuilder: (context, index) {
              final product = products[index];
              final inWishlist = isInWishlist(product);

              return GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ProductDetailsPage(product: product),
                    ),
                  );
                },
                child: Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      // Product Image
                      Expanded(
                        child: (product["image"] != null &&
                            product["image"].toString().isNotEmpty)
                            ? Image.network(
                          product["image"],
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) =>
                          const Icon(Icons.broken_image,
                              size: 80, color: Colors.grey),
                        )
                            : const Icon(Icons.image,
                            size: 80, color: Colors.grey),
                      ),

                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Column(
                          children: [
                            Text(
                              product["name"] ?? "Unnamed",
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold),
                            ),
                            Text(
                              "\$${product["price"] ?? "0"}",
                              style: const TextStyle(color: Colors.green),
                            ),
                            Row(
                              mainAxisAlignment:
                              MainAxisAlignment.spaceBetween,
                              children: [
                                IconButton(
                                  icon: Icon(
                                    inWishlist
                                        ? Icons.favorite
                                        : Icons.favorite_border,
                                    color: Colors.red,
                                  ),
                                  onPressed: () => toggleWishlist(product),
                                ),
                                ElevatedButton(
                                  onPressed: () => addToCart(product),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor:
                                    const Color(0xFF603813),
                                  ),
                                  child: const Text("Add", style: TextStyle(color: Colors.white),),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
