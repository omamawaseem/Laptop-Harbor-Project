import 'package:cloud_firestore/cloud_firestore.dart';

class DatabaseMethods{
  final CollectionReference users =
  FirebaseFirestore.instance.collection("users");

  Future<QuerySnapshot> getUserDetailsByEmail(String email) async {
    return await users.where("email", isEqualTo: email).get();
  }

  Future<void> addUserDetails(Map<String, dynamic> userInfoMap, String id) async {
    return await users.doc(id).set(userInfoMap);
  }
  Future addProducts(Map<String,dynamic> userInfoMap , String categoryName) async{
    return await FirebaseFirestore.instance
        .collection(categoryName)
        .add(userInfoMap);
  }
  Future<Stream<QuerySnapshot>> getProduct(String category) async{
    return await FirebaseFirestore.instance.collection(category).snapshots();
  }
  Future<QuerySnapshot> getUserbyEmail(String email) async{
    return await FirebaseFirestore.instance
        .collection('user')
        .where("email",isEqualTo: email)
        .get();
  }
  Future orderDetails(Map<String,dynamic> userInfoMap) async{
    return await FirebaseFirestore.instance
        .collection('order')
        .add(userInfoMap);
  }
  Future<Stream<QuerySnapshot>> getOrders(String email) async{
    return await FirebaseFirestore.instance
        .collection('order')
        .where('Email',isEqualTo: email)
        .snapshots();
  }
}