import 'package:flutter/material.dart';

class BillPage extends StatelessWidget {
  final String orderId;
  final List<Map<String, dynamic>> items;
  final String fullName;
  final String email;
  final String phone;
  final String address;
  final String city;
  final String country;
  final String zipcode;
  final String payment;

  const BillPage({
    super.key,
    required this.orderId,
    required this.items,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.address,
    required this.city,
    required this.country,
    required this.zipcode,
    required this.payment,
  });

  double get totalPrice =>
      items.fold(0, (sum, item) => sum + (item['price'] as num) * (item['quantity'] ?? 1));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Order Bill")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            const Text("Order Details",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text("Order ID: $orderId"),
            Text("Name: $fullName"),
            Text("Email: $email"),
            Text("Phone: $phone"),
            Text("Address: $address"),
            Text("City: $city"),
            Text("Country: $country"),
            Text("Zipcode: $zipcode"),
            Text("Payment Method: $payment"),
            const Divider(),

            const Text("Items",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ...items.map((item) {
              final quantity = item['quantity'] ?? 1;
              final price = (item['price'] as num).toDouble();
              return ListTile(
                title: Text(item['name']),
                subtitle: Text("$quantity × \$${price.toStringAsFixed(2)}"),
                trailing: Text("\$${(price * quantity).toStringAsFixed(2)}"),
              );
            }),
            const Divider(),

            ListTile(
              title: const Text("Total",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              trailing: Text(
                "\$${totalPrice.toStringAsFixed(2)}",
                style:
                const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
