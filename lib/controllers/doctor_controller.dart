import 'package:doc_book/data/fake_categories.dart';
import 'package:doc_book/data/fake_doctors.dart';
import 'package:doc_book/models/category.dart';
import 'package:doc_book/models/doctor.dart';
import 'package:get/get_rx/src/rx_types/rx_types.dart';
import 'package:get/get_state_manager/src/simple/get_controllers.dart';

class DoctorController extends GetxController {
  final doctors = <DoctorModel>[].obs;
  final categories = <CategoryModel>[].obs;
  final selectedCategory = ''.obs;
  final isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchCategories();
    fetchDoctors();
  }

  void fetchCategories() {
    // Load mock categories
    categories.assignAll(fakeCategories);
  }

  void fetchDoctors() {
    isLoading.value = true;
    // Load mock doctors
    doctors.assignAll(fakeDoctors);
    isLoading.value = false;
  }

  void selectCategory(String categoryId) {
    if (selectedCategory.value == categoryId) {
      selectedCategory.value = ''; // Deselect if tapped again
    } else {
      selectedCategory.value = categoryId;
    }
  }
}