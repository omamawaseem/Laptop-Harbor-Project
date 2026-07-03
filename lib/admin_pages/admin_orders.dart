import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dashboard.dart';

class AdminOrdersPage extends StatelessWidget {
  const AdminOrdersPage({super.key});

  Future<void> updateStatus(BuildContext context, String orderId, String newStatus) async {
    await FirebaseFirestore.instance
        .collection("orders")
        .doc(orderId)
        .update({"status": newStatus});

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Order marked as $newStatus ✅"),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const DashboardPage()),
            (route) => false,
      );
    }
  }

  Future<void> deleteOrder(BuildContext context, String orderId) async {
    await FirebaseFirestore.instance.collection("orders").doc(orderId).delete();

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Order deleted ❌"),
          backgroundColor: Colors.red,
        ),
      );

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const DashboardPage()),
            (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Manage Orders"),
        backgroundColor: Colors.blue,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("orders")
            .orderBy("createdAt", descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final orders = snapshot.data!.docs;

          if (orders.isEmpty) {
            return const Center(child: Text("No orders found."));
          }

          return ListView.builder(
            itemCount: orders.length,
            itemBuilder: (context, index) {
              final order = orders[index].data() as Map<String, dynamic>;
              final id = orders[index].id;

              final items = List<Map<String, dynamic>>.from(order["items"] ?? []);
              final total = order["totalPrice"] ?? 0.0;
              final status = order["status"] ?? "Pending";
              final username = order["username"] ?? "Guest";
              final userId = order["userId"] ?? "Unknown";

              return Card(
                margin: const EdgeInsets.all(10),
                child: ExpansionTile(
                  title: Text(
                    "Order #${id.substring(0, 6)} - \$${total.toStringAsFixed(2)}",
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text("Status: $status"),
                  children: [
                    ListTile(
                      title: const Text("Placed By"),
                      subtitle: Text("$username (ID: $userId)"),
                    ),
                    ListTile(
                      title: const Text("Shipping Address"),
                      subtitle: Text(order["address"] ?? ""),
                    ),
                    ListTile(
                      title: const Text("Billing Info"),
                      subtitle: Text(order["billing"] ?? ""),
                    ),
                    ListTile(
                      title: const Text("Payment Method"),
                      subtitle: Text(order["paymentMethod"] ?? ""),
                    ),
                    const Divider(),
                    const Padding(
                      padding: EdgeInsets.all(8.0),
                      child: Text("Items:",
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16)),
                    ),
                    ...items.map((item) => ListTile(
                      title: Text(item["name"] ?? "Unnamed"),
                      subtitle: Text(
                          "${item["quantity"] ?? 1} × \$${item["price"].toStringAsFixed(2)}"),
                      trailing: Text(
                          "\$${((item["price"] as num) * (item["quantity"] ?? 1)).toStringAsFixed(2)}"),
                    )),
                    ButtonBar(
                      children: [
                        ElevatedButton(
                          onPressed: () => updateStatus(context, id, "Approved"),
                          style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.orange),
                          child: const Text("Approve"),
                        ),
                        ElevatedButton(
                          onPressed: () => updateStatus(context, id, "Delivered"),
                          style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green),
                          child: const Text("Mark Delivered"),
                        ),
                        ElevatedButton(
                          onPressed: () => deleteOrder(context, id),
                          style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red),
                          child: const Text("Delete"),
                        ),
                      ],
                    )
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
