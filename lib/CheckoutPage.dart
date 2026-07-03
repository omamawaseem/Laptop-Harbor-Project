import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:pract25/Custom_Header.dart';
import '../utils/StorageHelper.dart';
import '../sharedPreferences.dart';
import 'data/BillPage.dart';

class CheckoutPage extends StatefulWidget {
  final List<Map<String, dynamic>> cartItems;

  const CheckoutPage({super.key, required this.cartItems});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final _formKey = GlobalKey<FormState>();

  // Form fields
  String fullName = "";
  String email = "";
  String phone = "";
  String address = "";
  String city = "";
  String country = "";
  String zipcode = "";
  String payment = "Cash on Delivery";

  String? username;
  String? userId;

  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    loadUserData();
  }

  Future<void> loadUserData() async {
    SharedPreferenceHelper prefs = SharedPreferenceHelper();
    username = await prefs.getUserName();
    userId = await prefs.getUserId();
    setState(() {});
  }

  double get totalPrice => widget.cartItems.fold(
    0,
        (sum, item) =>
    sum + (item['price'] as num) * (item['quantity'] ?? 1),
  );

  Future<void> placeOrder() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      setState(() => isLoading = true);

      try {
        final docRef =
        await FirebaseFirestore.instance.collection("orders").add({
          "items": widget.cartItems,
          "totalPrice": totalPrice,
          "fullName": fullName,
          "email": email,
          "phone": phone,
          "address": address,
          "city": city,
          "country": country,
          "zipcode": zipcode,
          "paymentMethod": payment,
          "status": "Pending",
          "createdAt": FieldValue.serverTimestamp(),
          "userId": userId ?? "guest",
          "username": username ?? "Guest",
        });

        final orderItems = widget.cartItems
            .map((item) => Map<String, dynamic>.from(item))
            .toList();

        await StorageHelper.saveList(StorageHelper.cartKey, []);
        widget.cartItems.clear();

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Order placed successfully!"),
            backgroundColor: Colors.green,
          ),
        );

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => BillPage(
              orderId: docRef.id,
              items: orderItems,
              fullName: fullName,
              email: email,
              phone: phone,
              address: address,
              city: city,
              country: country,
              zipcode: zipcode,
              payment: payment,
            ),
          ),
        );

      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Failed to place order: $e"),
            backgroundColor: Colors.red,
          ),
        );
      } finally {
        setState(() => isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(title: "Checkout"),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              const Text("Personal Information",
                  style: TextStyle(fontWeight: FontWeight.bold)),
              TextFormField(
                decoration: const InputDecoration(hintText: "Full Name"),
                onSaved: (val) => fullName = val ?? "",
                validator: (val) =>
                val == null || val.isEmpty ? "Enter your name" : null,
              ),
              TextFormField(
                decoration: const InputDecoration(hintText: "Email Address"),
                keyboardType: TextInputType.emailAddress,
                onSaved: (val) => email = val ?? "",
                validator: (val) =>
                val == null || val.isEmpty ? "Enter your email" : null,
              ),
              TextFormField(
                decoration: const InputDecoration(hintText: "Phone Number"),
                keyboardType: TextInputType.phone,
                onSaved: (val) => phone = val ?? "",
                validator: (val) =>
                val == null || val.isEmpty ? "Enter your phone number" : null,
              ),
              const SizedBox(height: 16),

              const Text("Shipping Information",
                  style: TextStyle(fontWeight: FontWeight.bold)),
              TextFormField(
                decoration: const InputDecoration(hintText: "Address"),
                onSaved: (val) => address = val ?? "",
                validator: (val) =>
                val == null || val.isEmpty ? "Enter your address" : null,
              ),
              TextFormField(
                decoration: const InputDecoration(hintText: "City"),
                onSaved: (val) => city = val ?? "",
                validator: (val) =>
                val == null || val.isEmpty ? "Enter your city" : null,
              ),
              TextFormField(
                decoration: const InputDecoration(hintText: "Country"),
                onSaved: (val) => country = val ?? "",
                validator: (val) =>
                val == null || val.isEmpty ? "Enter your country" : null,
              ),
              TextFormField(
                decoration: const InputDecoration(hintText: "Zipcode"),
                keyboardType: TextInputType.number,
                onSaved: (val) => zipcode = val ?? "",
                validator: (val) =>
                val == null || val.isEmpty ? "Enter your zipcode" : null,
              ),
              const SizedBox(height: 16),

              const Text("Payment Method",
                  style: TextStyle(fontWeight: FontWeight.bold)),
              DropdownButtonFormField<String>(
                value: payment,
                items: ["Cash on Delivery", "Credit Card", "PayPal"]
                    .map((e) =>
                    DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (val) => setState(() => payment = val ?? payment),
              ),
              const SizedBox(height: 16),

              const Text("Order Summary",
                  style: TextStyle(fontWeight: FontWeight.bold)),
              ...widget.cartItems.map((item) {
                final quantity = item['quantity'] ?? 1;
                final price = (item['price'] as num).toDouble();
                return ListTile(
                  title: Text(item['name']),
                  subtitle: Text("$quantity × \$${price.toStringAsFixed(2)}"),
                  trailing:
                  Text("\$${(price * quantity).toStringAsFixed(2)}"),
                );
              }),
              const Divider(),
              ListTile(
                title: const Text("Total",
                    style:
                    TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                trailing: Text("\$${totalPrice.toStringAsFixed(2)}",
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 18)),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: isLoading ? null : placeOrder,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF603813),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                  "Confirm Order",
                  style: TextStyle(fontSize: 16, color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
