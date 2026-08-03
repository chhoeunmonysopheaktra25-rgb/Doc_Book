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
    // Example: If token exists in GetStorage / SharedPreferences:
    // _user.value = UserModel(...);
    // isLoggedIn.value = true;
  }

  /// Authenticate user credentials
  Future<void> login(String email, String password) async {
    try {
      isLoading.value = true;

      // Simulate API network request delay
      await Future.delayed(const Duration(seconds: 2));

     
      final loggedInUser = UserModel(
        id: 'usr_101',
        name: 'Tra',
        email: email,
        phoneNumber: '+1 234 567 890',
        avatarUrl: 'https://i.pravatar.cc/300?img=11',
      );

      _user.value = loggedInUser;
      isLoggedIn.value = true;

      Get.offAllNamed(Routes.HOME);
    } catch (error) {
      Get.snackbar(
        'Login Failed',
        'Invalid credentials or network issue.',
        snackPosition: SnackPosition.BOTTOM,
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

      Get.offAllNamed(Routes.HOME);
    } catch (error) {
      Get.snackbar(
        'Registration Failed',
        'Could not create account. Please try again.',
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