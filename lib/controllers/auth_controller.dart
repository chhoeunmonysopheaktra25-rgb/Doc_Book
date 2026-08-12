import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/user.dart';
import '../routes/app_routes.dart';

class AuthController extends GetxController {
  // Reactive user state (nullable object)
  final Rxn<UserModel> _user = Rxn<UserModel>();
  UserModel? get user => _user.value;

  // Reactive state flags
  final RxBool isLoading = false.obs;
  final RxBool isLoggedIn = false.obs;

  @override
  void onInit() {
    super.onInit();
    _checkInitialAuthState();
  }

  /// Simulate checking locally stored session token on app startup
  void _checkInitialAuthState() async {
    // Example: Check token from GetStorage
  }

  /// Authenticate user credentials
  Future<void> login(String name, String email, String password) async {
    final cleanName = name.trim();
    final cleanEmail = email.trim();
    final cleanPassword = password.trim();

    if (cleanEmail.isEmpty || cleanPassword.isEmpty) {
      Get.snackbar(
        'Validation Error',
        'Please fill in both email and password.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.amber.shade100,
        colorText: Colors.black,
      );
      return;
    }

    try {
      isLoading.value = true;

      // Simulate API network request delay
      await Future.delayed(const Duration(seconds: 2));

      // ✅ បង្កើត UserModel និងរក្សាទុកចូលទៅក្នុង _user
      final loggedInUser = UserModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: cleanName.isNotEmpty ? cleanName : 'User',
        email: cleanEmail,
      );

      _user.value = loggedInUser;
      isLoggedIn.value = true;

      Get.snackbar(
        'Login Successful',
        'Welcome back, ${loggedInUser.name}!',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.shade100,
        colorText: Colors.green.shade900,
      );

      // ✅ ប្តូរទៅកាន់ Screen បន្ទាប់
      Get.offAllNamed(Routes.MAIN);
    } catch (error, stackTrace) {
      debugPrint("=== LOGIN ERROR ===");
      debugPrint(error.toString());
      debugPrint(stackTrace.toString());

      Get.snackbar(
        'Login Failed',
        error.toString(),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade100,
        colorText: Colors.red.shade900,
      );
    } finally {
      isLoading.value = false;
    }
  }

  /// Register new patient user
  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      isLoading.value = true;

      await Future.delayed(const Duration(seconds: 2));

      final newUser = UserModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: name,
        email: email,
      );

      _user.value = newUser;
      isLoggedIn.value = true;

      Get.snackbar(
        'Registration Successful',
        'Welcome, $name!',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.shade100,
        colorText: Colors.green.shade900,
      );

      Get.offAllNamed(Routes.MAIN);
    } catch (error) {
      Get.snackbar(
        'Registration Failed',
        error.toString(),
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  /// Clear user state and navigate to login screen
  void logout() {
    _user.value = null;
    isLoggedIn.value = false;
    Get.offAllNamed(Routes.LOGIN);
  }
}