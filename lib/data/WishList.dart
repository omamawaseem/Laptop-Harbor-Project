import 'package:flutter/material.dart';
import '../Wishlist_data.dart';
import 'ProductDetailsPage.dart';

class Wishlist extends StatefulWidget {
  const Wishlist({super.key});

  @override
  State<Wishlist> createState() => _WishlistState();
}

class _WishlistState extends State<Wishlist> {
  @override
  void initState() {
    super.initState();
    Future.wait([WishlistStorage.loadWishlist(), CartStorage.loadCart()]).then((_) {
      setState(() {});
    });
  }

  Future<void> moveToCart(int index) async {
    final item = wishlistItems[index];
    await CartStorage.addToCart(item);
    await WishlistStorage.removeFromWishlist(item["name"]);
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("${item["name"]} moved to cart 🛒")),
    );
  }

  Future<void> removeItem(int index) async {
    final item = wishlistItems[index];
    await WishlistStorage.removeFromWishlist(item["name"]);
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("${item["name"]} removed from wishlist")),
    );
  }

  Future<void> clearWishlist() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Clear Wishlist?"),
        content: const Text("This will remove all items from your wishlist."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Cancel")),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text("Clear")),
        ],
      ),
    );

    if (confirm == true) {
      await WishlistStorage.clearWishlist();
      setState(() {});
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Wishlist cleared 🗑️")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Wishlist"),
        actions: [
          if (wishlistItems.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_forever, color: Colors.red),
              onPressed: clearWishlist,
            ),
        ],
      ),
      body: wishlistItems.isEmpty
          ? const Center(
        child: Text(
          "No items in wishlist",
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      )
          : ListView.builder(
        itemCount: wishlistItems.length,
        itemBuilder: (context, index) {
          final item = wishlistItems[index];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: ListTile(
              leading: GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ProductDetailsPage(product: item),
                    ),
                  );
                },
                child: Image.network(
                  item["image"],
                  width: 60,
                  height: 60,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) =>
                  const Icon(Icons.broken_image, size: 40),
                ),
              ),
              title: Text(item["name"]),
              subtitle: Text("\$${(item["price"] as num).toStringAsFixed(2)}"),
              trailing: Wrap(
                spacing: 8,
                children: [
                  IconButton(
                    icon: const Icon(Icons.shopping_cart, color: Colors.green),
                    onPressed: () => moveToCart(index),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () => removeItem(index),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
