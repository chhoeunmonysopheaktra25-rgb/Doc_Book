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
  final filteredDoctors = <DoctorModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchCategories();
    fetchDoctors();
  }

  void fetchCategories() {
    categories.assignAll(fakeCategories);
  }

  void fetchDoctors() {
    isLoading.value = true;
    doctors.assignAll(fakeDoctors);
    filteredDoctors.assignAll(fakeDoctors); //  បន្ថែមបន្ទាត់នេះ៖ Assign ទិន្នន័យដំបូងចូល filteredDoctors
    isLoading.value = false;
  }

  void selectCategory(String categoryId) {
    if (selectedCategory.value == categoryId) {
      selectedCategory.value = '';
    } else {
      selectedCategory.value = categoryId;
    }
  }

  void searchDoctor(String query) {
    if (query.trim().isEmpty) {
      filteredDoctors.assignAll(doctors);
    } else {
      final lowercaseQuery = query.toLowerCase().trim();
      filteredDoctors.assignAll(
        doctors.where((doctor) {
          final nameMatches = doctor.name.toLowerCase().contains(lowercaseQuery);
          final specialtyMatches = doctor.specialty != null && 
              doctor.specialty!.toLowerCase().contains(lowercaseQuery);
          return nameMatches || specialtyMatches;
        }).toList(),
      );
    }
  }
}