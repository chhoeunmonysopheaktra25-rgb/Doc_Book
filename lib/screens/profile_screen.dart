import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/auth_controller.dart';
import '../utils/app_colors.dart';
import '../utils/app_constants.dart';
import '../widgets/custom_button.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title:  Text('Profile'), elevation: 0),
      body: Padding(
        padding:  EdgeInsets.all(AppConstants.paddingMedium),
        child: Column(
          children: [
             SizedBox(height: 20),
             CircleAvatar(
              radius: 50,
              backgroundColor: AppColors.primaryLight,
              child: Icon(Icons.person, size: 60, color: AppColors.primary),
            ),
             SizedBox(height: 16),
            Obx(() => Text(
                  authController.user?.name ?? 'John Doe',
                  style:  TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                )),
             SizedBox(height: 4),
            Obx(() => Text(
                  authController.user?.email ?? 'patient@example.com',
                  style:  TextStyle(color: AppColors.textSecondary),
                )),
             Spacer(),

            CustomButton(
              text: 'Log Out',
              type: CustomButtonType.outline,
              onPressed: () => authController.logout(),
            ),
             SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}