import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:pract25/Custom_Header.dart';
import 'package:pract25/PrimaryHeaderContainer.dart';
import '../AddToCartPage.dart';
import '../CustomSearchBar.dart';
import '../Wishlist_data.dart';
import '../sharedPreferences.dart';
import '../utils/StorageHelper.dart';
import 'BrandProductsPage.dart';
import 'ProductDetailsPage.dart';




class Homepage extends StatefulWidget {
  const Homepage({super.key});

  @override
  State<Homepage> createState() => _HomepageState();
}

class _HomepageState extends State<Homepage> {
  final Color brown = const Color(0xFF603813);
  final Color coolGray = const Color(0xFF8E98A8);
  String? username;
  List<Map<String, dynamic>> cartItems = [];
  String searchQuery = "";

  @override
  void initState() {
    super.initState();
    loadUserData();
    loadCart();
  }

  Future<void> loadUserData() async {
    SharedPreferenceHelper prefs = SharedPreferenceHelper();
    final name = await prefs.getUserName();
    setState(() {
      username = name ?? "Guest";
    });
  }

  Future<void> loadCart() async {
    final storedCart = await StorageHelper.loadList(StorageHelper.cartKey);
    setState(() {
      cartItems = storedCart
          .map((item) => Map<String, dynamic>.from(item as Map))
          .toList();
    });
  }

  void addToCart(Map<String, dynamic> product) {
    final index = cartItems.indexWhere((item) => item["name"] == product["name"]);
    if (index != -1) {
      cartItems[index]["quantity"] += 1;
    } else {
      cartItems.add({
        "name": product["name"],
        "price": product["price"],
        "image": product["image"],
        "quantity": 1,
      });
    }
    StorageHelper.saveList(StorageHelper.cartKey, cartItems);
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("${product["name"]} added to cart")),
    );
  }

  @override
  Widget build(BuildContext context) {
    int totalCartQuantity =
    cartItems.fold(0, (sum, item) => sum + (item["quantity"] as int));

    return Scaffold(
      backgroundColor: const Color(0xFFFEF7FF),

      body: PrimaryHeaderContainer(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomAppBar(
                title: " ${username ?? "Guest"}",
                showActionIcon: true,
                actions: [
                  Stack(
                    children: [
                      IconButton(
                        icon: const Icon(Iconsax.shopping_cart),
                        onPressed: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  AddToCartPage(cartItems: cartItems),
                            ),
                          );
                          loadCart();
                        },
                      ),
                      if (totalCartQuantity > 0)
                        Positioned(
                          right: 6,
                          top: 6,
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              color: Colors.red,
                              shape: BoxShape.circle,
                            ),
                            child: Text(
                              totalCartQuantity.toString(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 20),
              CustomSearchBar(
                hintText: "Search for products...",
                onChanged: (value) {
                  setState(() {
                    searchQuery = value.toLowerCase();
                  });
                },
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: Text(
                  "Explore by Brands",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              StreamBuilder(
                stream: FirebaseFirestore.instance.collection("categories").snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return const Center(child: Text("No categories found"));
                  }
                  final categories = snapshot.data!.docs
                      .map((doc) => doc.data() as Map<String, dynamic>)
                      .where((cat) {
                    final name = (cat["name"] ?? "").toString().toLowerCase();
                    return name.contains(searchQuery);
                  })
                      .toList();
                  if (categories.isEmpty) {
                    return const Center(child: Text("No matching categories"));
                  }
                  return SizedBox(
                    height: 80,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: categories.length,
                      itemBuilder: (context, index) {
                        final data = categories[index];
                        final name = data["name"] ?? "Unnamed";
                        return GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => BrandProductsPage(brandName: name),
                              ),
                            );
                          },
                          child: Container(
                            width: 100,
                            margin: const EdgeInsets.only(right: 10),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.05),
                                  blurRadius: 5,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Center(
                              child: Text(
                                name,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: Text(
                  "Popular Products",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              StreamBuilder(
                stream: FirebaseFirestore.instance
                    .collection("products")
                    .where("available", isEqualTo: true)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (!snapshot.hasData) {
                    return const Center(child: Text("No products found"));
                  }
                  final products = snapshot.data!.docs
                      .map((doc) => doc.data() as Map<String, dynamic>)
                      .where((product) {
                    final name = (product["name"] ?? "").toString().toLowerCase();
                    return name.contains(searchQuery);
                  })
                      .toList();
                  if (products.isEmpty) {
                    return const Center(child: Text("No products match your search"));
                  }
                  return GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16),
                    itemCount: products.length,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      childAspectRatio: 0.72,
                    ),
                    itemBuilder: (context, index) {
                      final product = products[index];
                      final isInWishlist =
                      wishlistItems.any((e) => e["name"] == product["name"]);
                      return ProductCard(
                        product: product,
                        brown: brown,
                        onWishlistTap: () {
                          setState(() {
                            if (isInWishlist) {
                              wishlistItems.removeWhere(
                                      (e) => e["name"] == product["name"]);
                            } else {
                              wishlistItems.add(product);
                            }
                            StorageHelper.saveList(
                                StorageHelper.wishlistKey, wishlistItems);
                          });
                        },
                        onAddToCart: () => addToCart(product),
                      );
                      loadCart();
                    },
                  );
                },
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class ProductCard extends StatelessWidget {
  final Map<String, dynamic> product;
  final Color brown;
  final VoidCallback? onWishlistTap;
  final VoidCallback? onAddToCart;

  const ProductCard({
    super.key,
    required this.product,
    required this.brown,
    this.onWishlistTap,
    this.onAddToCart,
  });

  @override
  Widget build(BuildContext context) {
    final isInWishlist =
    wishlistItems.any((e) => e["name"] == product["name"]);
    final imageUrl = product["image"]?.toString();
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
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 3,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: imageUrl != null && imageUrl.isNotEmpty
                  ? Image.network(
                imageUrl,
                fit: BoxFit.contain,
                loadingBuilder: (context, child, progress) {
                  if (progress == null) return child;
                  return const Center(child: CircularProgressIndicator());
                },
                errorBuilder: (context, error, stackTrace) =>
                const Icon(Icons.broken_image,
                    size: 80, color: Colors.grey),
              )
                  : const Icon(Icons.image, size: 80, color: Colors.grey),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product["name"] ?? "Unnamed",
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "\$${product["price"]}",
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.green,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 40,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          icon: Icon(
                            isInWishlist
                                ? Icons.favorite
                                : Icons.favorite_border,
                            color: Colors.red,
                            size: 24,
                          ),
                          onPressed: onWishlistTap,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(left: 8.0),
                            child: ElevatedButton(
                              onPressed: onAddToCart,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: brown,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 8,
                                  horizontal: 12,
                                ),
                              ),
                              child: const FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  "Add to Cart",
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
