import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:pract25/models/CategoryModel.dart';

class CategoryRepository extends GetxController {
  static CategoryRepository get instance => Get.find();
  final _db = FirebaseFirestore.instance;

  Future<List<CategoryModel>> getAllCategories() async {
    try {
      final snapshot = await _db.collection('Categories').get();
      final list = snapshot.docs
          .map((document) => CategoryModel.fromSnapshot(document))
          .toList();
      return list;
    } on FirebaseException catch (e) {
      throw Exception("Firebase error: ${e.message}");
    } on PlatformException catch (e) {
      throw Exception("Platform error: ${e.message}");
    } catch (e) {
      throw Exception('Something went wrong. Please try again');
    }
  }
}
