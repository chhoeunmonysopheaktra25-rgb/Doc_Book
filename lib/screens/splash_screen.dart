
import 'package:doc_book/controllers/auth_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../routes/app_routes.dart';
import '../utils/app_colors.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigateNext();
  }

  void _navigateNext() async {
    await Future.delayed( Duration(seconds: 2));
    final authController = Get.find<AuthController>();
    if (authController.user != null) {
      Get.offAllNamed(Routes.HOME);
    } else {
      Get.offAllNamed(Routes.LOGIN);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding:  EdgeInsets.all(20),
              decoration:  BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child:  Icon(Icons.local_hospital_rounded, size: 60, color: AppColors.primary),
            ),
             SizedBox(height: 24),
             Text(
              'Doctor Care',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: 0.5,
              ),
            ),
             SizedBox(height: 8),
             Text(
              'Your Health, Our Priority',
              style: TextStyle(fontSize: 14, color: AppColors.primaryLight),
            ),
          ],
        ),
      ),
    );
  }
}