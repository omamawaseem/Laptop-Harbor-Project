import 'package:get/get.dart';
import 'package:pract25/models/CategoryModel.dart';
import 'package:pract25/repositories/categories/Category_repository.dart';

class CategoryController extends GetxController {
  static CategoryController get instance => Get.find();

  final _categoryRepository = Get.put(CategoryRepository());

  var categories = <CategoryModel>[].obs;

  var isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchCategories();
  }

  Future<void> fetchCategories() async {
    try {
      isLoading.value = true;
      final categoryList = await _categoryRepository.getAllCategories();
      categories.assignAll(categoryList);
    } catch (e) {
      Get.snackbar("Error", e.toString());
    } finally {
      isLoading.value = false;
    }
  }
}
