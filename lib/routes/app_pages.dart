import 'package:get/get.dart';

// Routes Constant
import 'app_routes.dart';

// Controllers
import '../controllers/auth_controller.dart';
import '../controllers/doctor_controller.dart';
import '../controllers/appointment_controller.dart';

// Screens
import '../screens/splash_screen.dart';
import '../screens/login_screen.dart';
import '../screens/home_screen.dart';
import '../screens/doctor_detail_screen.dart';
import '../screens/book_appointment_screen.dart';
import '../screens/appointment_screen.dart';
import '../screens/profile_screen.dart';

class AppPages {
  // Initial route when app starts
  static const INITIAL = Routes.SPLASH;

  static final routes = [
    // Splash Screen
    GetPage(
      name: Routes.SPLASH,
      page: () => const SplashScreen(),
      transition: Transition.fade,
    ),

    // Login Screen
    GetPage(
      name: Routes.LOGIN,
      page: () => const LoginScreen(),
      binding: BindingsBuilder(() {
        Get.lazyPut<AuthController>(() => AuthController());
      }),
      transition: Transition.rightToLeft,
    ),

    // Home Screen
    GetPage(
      name: Routes.HOME,
      page: () => const HomeScreen(),
      binding: BindingsBuilder(() {
        Get.lazyPut<DoctorController>(() => DoctorController());
        Get.lazyPut<AppointmentController>(() => AppointmentController());
      }),
      transition: Transition.fadeIn,
    ),

    // Doctor Detail Screen
    GetPage(
      name: Routes.DOCTOR_DETAIL,
      page: () => const DoctorDetailScreen(),
      transition: Transition.rightToLeft,
    ),

    // Book Appointment Screen
    GetPage(
      name: Routes.BOOK_APPOINTMENT,
      page: () => const BookAppointmentScreen(),
      binding: BindingsBuilder(() {
        Get.lazyPut<AppointmentController>(() => AppointmentController());
      }),
      transition: Transition.cupertino,
    ),

    // Appointments List Screen
    GetPage(
      name: Routes.APPOINTMENT,
      page: () => const AppointmentScreen(),
      binding: BindingsBuilder(() {
        Get.lazyPut<AppointmentController>(() => AppointmentController());
      }),
      transition: Transition.rightToLeft,
    ),

    // User Profile Screen
    GetPage(
      name: Routes.PROFILE,
      page: () => const ProfileScreen(),
      transition: Transition.rightToLeft,
    ),
  ];
}