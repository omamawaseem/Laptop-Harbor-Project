import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminBrandsPage extends StatelessWidget {
  const AdminBrandsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Brands")),
      body: StreamBuilder(
        stream: FirebaseFirestore.instance.collection("brands").snapshots(),
        builder: (context, AsyncSnapshot<QuerySnapshot> snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("No Brands Found"));
          }
          return ListView(
            children: snapshot.data!.docs.map((doc) {
              return ListTile(
                leading: const Icon(Icons.branding_watermark),
                title: Text(doc['name']),
              );
            }).toList(),
          );
        },
      ),
    );
  }
}
