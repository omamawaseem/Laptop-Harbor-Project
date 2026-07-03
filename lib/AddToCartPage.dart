import 'package:flutter/material.dart';
import '../utils/StorageHelper.dart';
import 'CheckoutPage.dart';

class AddToCartPage extends StatefulWidget {
  final List<Map<String, dynamic>> cartItems;

  const AddToCartPage({super.key, required this.cartItems});

  @override
  State<AddToCartPage> createState() => _AddToCartPageState();
}

class _AddToCartPageState extends State<AddToCartPage> {
  late List<Map<String, dynamic>> cart;

  @override
  void initState() {
    super.initState();
    cart = List.from(widget.cartItems);
  }

  double get totalPrice => cart.fold(
    0,
    (sum, item) => sum + (item['price'] as num) * (item['quantity'] ?? 1),
  );

  void incrementQuantity(int index) {
    setState(() {
      cart[index]['quantity'] = (cart[index]['quantity'] ?? 1) + 1;
      StorageHelper.saveList(StorageHelper.cartKey, cart);
    });
  }

  void decrementQuantity(int index) {
    setState(() {
      if ((cart[index]['quantity'] ?? 1) > 1) {
        cart[index]['quantity'] -= 1;
        StorageHelper.saveList(StorageHelper.cartKey, cart);
      }
    });
  }

  void removeItem(int index) {
    setState(() {
      cart.removeAt(index);
      StorageHelper.saveList(StorageHelper.cartKey, cart);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Shopping Cart"),
      ),
      body:
          cart.isEmpty
              ? const Center(child: Text("Your cart is empty"))
              : Column(
                children: [
                  Expanded(
                    child: ListView.builder(
                      itemCount: cart.length,
                      itemBuilder: (context, index) {
                        final item = cart[index];
                        return Card(
                          margin: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          child: ListTile(
                            leading: Image.network(
                              item['image'],
                              width: 50,
                              height: 50,
                              fit: BoxFit.cover,
                              errorBuilder:
                                  (_, __, ___) => const Icon(Icons.error),
                            ),
                            title: Text(item['name']),
                            subtitle: Text(
                              "\$${(item['price'] * (item['quantity'] ?? 1)).toStringAsFixed(2)}",
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  onPressed: () => decrementQuantity(index),
                                  icon: const Icon(Icons.remove),
                                ),
                                Text("${item['quantity'] ?? 1}"),
                                IconButton(
                                  onPressed: () => incrementQuantity(index),
                                  icon: const Icon(Icons.add),
                                ),
                                IconButton(
                                  onPressed: () => removeItem(index),
                                  icon: const Icon(
                                    Icons.delete,
                                    color: Colors.red,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(16),
                    color: Colors.white,
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              "Total",
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              "\$${totalPrice.toStringAsFixed(2)}",
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.green,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder:
                                      (context) =>
                                          CheckoutPage(cartItems: cart),
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF603813),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: const Text(
                              "Checkout",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
    );
  }
}
