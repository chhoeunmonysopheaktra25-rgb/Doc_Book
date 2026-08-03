import 'package:get/get.dart';
import '../controllers/auth_controller.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    /// Injects AuthController globally so authentication state is available across all screens.
    /// `permanent: true` prevents GetX from removing this instance from memory on route transitions.
    Get.put<AuthController>(AuthController(), permanent: true);
  }
}