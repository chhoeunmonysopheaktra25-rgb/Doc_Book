import 'package:doc_book/controllers/auth_controller.dart';
import 'package:doc_book/controllers/doctor_controller.dart';
import 'package:doc_book/routes/app_routes.dart';
import 'package:doc_book/utils/app_colors.dart';
import 'package:doc_book/utils/app_constants.dart';
import 'package:doc_book/widgets/category_card.dart';
import 'package:doc_book/widgets/doctor_card.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final doctorController = Get.find<DoctorController>();
    final authController = Get.find<AuthController>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        elevation: 0,
        leading: const Icon(Icons.menu, color: AppColors.textPrimary),
        backgroundColor: Colors.white,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Obx(
              () => Text(
                authController.user?.name ?? 'Patient',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Search Input Field
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: TextFormField(
                decoration: InputDecoration(
                  hintText: 'Search doctors, specialties...',
                  prefixIcon: const Icon(Icons.search, color: AppColors.textSecondary),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Categories Header
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: AppConstants.paddingMedium),
              child: Text(
                'Categories',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Categories Horizontal ListView
            SizedBox(
              height: 48,
              child: Obx(
                () => ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: AppConstants.paddingMedium),
                  scrollDirection: Axis.horizontal,
                  itemCount: doctorController.categories.length,
                  separatorBuilder: (context, index) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final cat = doctorController.categories[index];
                    final isSelected = doctorController.selectedCategory.value == cat.id;

                    return CategoryCard(
                      category: cat,
                      isSelected: isSelected,
                      onTap: () => doctorController.selectCategory(cat.id),
                    );
                  },
                ),
              ),
            ),

            const SizedBox(height: 24.0),

            // Top Doctors Header
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: AppConstants.paddingMedium),
              child: Text(
                'Top Doctors',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            const SizedBox(height: 8),

            // Doctors List View (Wrapped in Single Obx)
            Obx(() {
              if (doctorController.isLoading.value) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(32),
                    child: CircularProgressIndicator(),
                  ),
                );
              }

              final filteredDoctors = doctorController.selectedCategory.value.isEmpty
                  ? doctorController.doctors
                  : doctorController.doctors
                      .where((d) => d.categoryId == doctorController.selectedCategory.value)
                      .toList();

              if (filteredDoctors.isEmpty) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(32.0),
                    child: Text('No doctors found for this category.'),
                  ),
                );
              }

              return ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: filteredDoctors.length,
                itemBuilder: (context, index) {
                  final doctor = filteredDoctors[index];
                  return DoctorCard(
                    doctor: doctor,
                    onTap: () => Get.toNamed(Routes.DOCTOR_DETAIL, arguments: doctor),
                  );
                },
              );
            }), // 💡 ត្រូវបានបិទ Obx ត្រឹមត្រូវ (កាលពីមុនបិទលើសមួយ)
          ],
        ),
      ),
    );
  }
}