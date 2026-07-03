import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:pract25/admin_pages/admin_brands.dart';
import 'package:pract25/admin_pages/admin_categories.dart';
import 'admin_orders.dart';
import 'admin_products.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  Stream<int> getCount(String collectionName) {
    return FirebaseFirestore.instance
        .collection(collectionName)
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Admin Dashboard"),
        backgroundColor: Colors.blue,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          children: [
            buildDashboardCard(
              context,
              title: "Products",
              icon: Icons.shopping_bag,
              color: Colors.orange,
              stream: getCount("products"),
              page: const AdminProductsPage(),
            ),
            buildDashboardCard(
              context,
              title: "Categories",
              icon: Icons.category,
              color: Colors.green,
              stream: getCount("categories"),
              page: const AdminCategoriesPage(),
            ),
            buildDashboardCard(
              context,
              title: "Brands",
              icon: Icons.branding_watermark,
              color: Colors.purple,
              stream: getCount("brands"),
              page: const AdminBrandsPage(),
            ),
            buildDashboardCard(
              context,
              title: "Orders",
              icon: Icons.shopping_cart,
              color: Colors.red,
              stream: getCount("orders"),
              page: const AdminOrdersPage(),
            ),
          ],
        ),
      ),
    );
  }

  // 🔹 Reusable Card Widget
  Widget buildDashboardCard(
      BuildContext context, {
        required String title,
        required IconData icon,
        required Color color,
        required Stream<int> stream,
        required Widget page,
      }) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => page),
        );
      },
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 4,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: color.withOpacity(0.1),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 50, color: color),
              const SizedBox(height: 10),
              Text(
                title,
                style: TextStyle(
                    fontSize: 20, fontWeight: FontWeight.bold, color: color),
              ),
              const SizedBox(height: 8),
              StreamBuilder<int>(
                stream: stream,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Text("Loading...");
                  }
                  return Text(
                    "${snapshot.data ?? 0} Records",
                    style: const TextStyle(fontSize: 16, color: Colors.black87),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
