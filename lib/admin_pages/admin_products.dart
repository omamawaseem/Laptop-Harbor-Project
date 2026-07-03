import 'dart:typed_data'; // For storing image bytes
import 'package:flutter/foundation.dart'; // for kIsWeb
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

class AdminProductsPage extends StatefulWidget {
  const AdminProductsPage({super.key});

  @override
  State<AdminProductsPage> createState() => _AdminProductsPageState();
}

class _AdminProductsPageState extends State<AdminProductsPage> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController descController = TextEditingController();
  final TextEditingController priceController = TextEditingController();
  final TextEditingController qtyController = TextEditingController();

  bool available = true;
  String? selectedCategory;
  String? uploadedImageUrl;
  Uint8List? _imageBytes;

  /// ✅ Pick image (works on Web & Mobile)
  Future<void> pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      if (kIsWeb) {
        _imageBytes = await pickedFile.readAsBytes();
      } else {
        _imageBytes = await pickedFile.readAsBytes();
      }

      // Upload to Firebase Storage
      try {
        final storageRef = FirebaseStorage.instance
            .ref()
            .child("product_images/${DateTime.now().millisecondsSinceEpoch}_${pickedFile.name}");
        final uploadTask = await storageRef.putData(_imageBytes!);

        final downloadUrl = await uploadTask.ref.getDownloadURL();
        setState(() {
          uploadedImageUrl = downloadUrl;
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Image uploaded successfully ✅")),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Image upload failed: $e")),
          );
        }
      }

      setState(() {}); // Refresh UI to show picked image
    }
  }

  /// ✅ Add product
  Future<void> addProduct() async {
    final docRef = FirebaseFirestore.instance.collection('products').doc();
    await docRef.set({
      'id': docRef.id,
      'name': nameController.text,
      'description': descController.text,
      'price': double.tryParse(priceController.text) ?? 0,
      'quantity': int.tryParse(qtyController.text) ?? 0,
      'category': selectedCategory ?? "",
      'available': available,
      'image': uploadedImageUrl ?? "",
    });
    clearForm();
  }

  /// ✅ Delete product
  Future<void> deleteProduct(String id) async {
    await FirebaseFirestore.instance.collection('products').doc(id).delete();
  }

  /// ✅ Update product
  Future<void> updateProduct(String id) async {
    await FirebaseFirestore.instance.collection('products').doc(id).update({
      'name': nameController.text,
      'description': descController.text,
      'price': double.tryParse(priceController.text) ?? 0,
      'quantity': int.tryParse(qtyController.text) ?? 0,
      'category': selectedCategory ?? "",
      'available': available,
      'image': uploadedImageUrl ?? "",
    });
  }

  /// ✅ Clear form
  void clearForm() {
    nameController.clear();
    descController.clear();
    priceController.clear();
    qtyController.clear();
    selectedCategory = null;
    available = true;
    uploadedImageUrl = null;
    _imageBytes = null;
    setState(() {});
  }

  /// ✅ Dialog for Add/Update
  void showProductDialog({String? id, Map<String, dynamic>? existingData}) {
    if (existingData != null) {
      nameController.text = existingData['name'];
      descController.text = existingData['description'];
      priceController.text = existingData['price'].toString();
      qtyController.text = existingData['quantity'].toString();
      selectedCategory = existingData['category'];
      available = existingData['available'];
      uploadedImageUrl = existingData['image'];
    }

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(id == null ? "Add Product" : "Update Product"),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(controller: nameController, decoration: const InputDecoration(labelText: "Name")),
              TextField(controller: descController, decoration: const InputDecoration(labelText: "Description")),
              TextField(controller: priceController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: "Price")),
              TextField(controller: qtyController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: "Quantity")),
              StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance.collection('categories').snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) return const CircularProgressIndicator();
                  final categories = snapshot.data!.docs;
                  return DropdownButtonFormField<String>(
                    value: categories.any((doc) => doc['name'] == selectedCategory) ? selectedCategory : null,
                    decoration: const InputDecoration(labelText: "Select Category"),
                    items: categories.map((doc) {
                      return DropdownMenuItem<String>(
                        value: doc['name'],
                        child: Text(doc['name']),
                      );
                    }).toList(),
                    onChanged: (val) {
                      setState(() {
                        selectedCategory = val;
                      });
                    },
                  );
                },
              ),
              const SizedBox(height: 10),
              ElevatedButton(onPressed: pickImage, child: const Text("Upload Image")),
              if (_imageBytes != null)
                Padding(
                  padding: const EdgeInsets.all(10),
                  child: Image.memory(_imageBytes!, height: 80),
                )
              else if (uploadedImageUrl != null)
                Padding(
                  padding: const EdgeInsets.all(10),
                  child: Image.network(uploadedImageUrl!, height: 80),
                ),
              SwitchListTile(
                title: const Text("Available"),
                value: available,
                onChanged: (val) {
                  setState(() {
                    available = val;
                  });
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () async {
              if (id == null) {
                await addProduct();
              } else {
                await updateProduct(id);
              }
              Navigator.pop(context);
            },
            child: Text(id == null ? "Add" : "Update"),
          ),
        ],
      ),
    ).then((_) => clearForm());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Manage Products"), backgroundColor: Colors.blue),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('products').snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final products = snapshot.data!.docs;
          if (products.isEmpty) return const Center(child: Text("No products added yet."));
          return ListView.builder(
            itemCount: products.length,
            itemBuilder: (context, index) {
              final product = products[index].data() as Map<String, dynamic>;
              final id = products[index].id;
              return Card(
                margin: const EdgeInsets.all(8),
                child: ListTile(
                  leading: product['image'] != null && product['image'].toString().isNotEmpty
                      ? Image.network(product['image'], width: 50, height: 50, fit: BoxFit.cover)
                      : const Icon(Icons.image, size: 40),
                  title: Text(product['name']),
                  subtitle: Text(
                    "Price: ${product['price']} | Qty: ${product['quantity']} | Category: ${product['category']} | Available: ${product['available'] ? "Yes" : "No"}",
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(icon: const Icon(Icons.edit, color: Colors.blue), onPressed: () => showProductDialog(id: id, existingData: product)),
                      IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => deleteProduct(id)),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => showProductDialog(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
