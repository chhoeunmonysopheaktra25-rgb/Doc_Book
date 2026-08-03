import 'package:doc_book/controllers/auth_controller.dart';
import 'package:doc_book/controllers/doctor_controller.dart';
import 'package:doc_book/routes/app_routes.dart';
import 'package:doc_book/utils/app_colors.dart';
import 'package:doc_book/utils/app_constants.dart';
import 'package:doc_book/widgets/category_card.dart';
import 'package:doc_book/widgets/doctor_card.dart';
import 'package:flutter/material.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_instance/src/extension_instance.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';
import 'package:get/get_rx/src/rx_types/rx_types.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';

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
        backgroundColor: Colors.white,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
             Text('Hello,', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
            Obx(() => Text(
                  authController.user?.name ?? 'Patient',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                )),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.bookmark_outline, color: AppColors.textPrimary),
            onPressed: () => Get.toNamed(Routes.APPOINTMENT),
          ),
          IconButton(
            icon: const Icon(Icons.person_outline, color: AppColors.textPrimary),
            onPressed: () => Get.toNamed(Routes.PROFILE),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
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
             SizedBox(height: 20),
            // Categories Section
             Padding(
              padding: EdgeInsets.symmetric(horizontal: AppConstants.paddingMedium),
              child: Text(
                'Categories',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
              ),
            ),
             SizedBox(height: 12),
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
                    return Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: doctorController.selectedCategory.value == cat.id ? AppColors.primary : Colors.white,
                        borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: CategoryCard(
                        category: cat,
                        isSelected: doctorController.selectedCategory.value == cat.id,
                        onTap: () => doctorController.selectCategory(cat.id),
                      ),
                    );
                  },
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Top Doctors List
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: AppConstants.paddingMedium),
              child: Text(
                'Top Doctors',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
              ),
            ),
            const SizedBox(height: 8),

            Obx(() {
              if (doctorController.isLoading.value) {
                return const Center(child: Padding(padding: EdgeInsets.all(32), child: CircularProgressIndicator()));
              }

              final filteredDoctors = doctorController.selectedCategory.isEmpty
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
            }),
          ],
        ),
      ),
    );
  }
}