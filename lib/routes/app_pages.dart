import 'package:doc_book/screens/book_appointment_screen.dart';
import 'package:doc_book/screens/doctor_detail_screen.dart';
import 'package:doc_book/screens/history_screen.dart';
import 'package:doc_book/screens/home_screen.dart';
import 'package:doc_book/screens/search_screen.dart';
import 'package:get/get.dart';

// Routes constant
import 'app_routes.dart';

// Controllers
import '../controllers/auth_controller.dart';
import '../controllers/doctor_controller.dart';
import '../controllers/appointment_controller.dart';
import '../controllers/notification_controller.dart';

// Screens
import '../screens/splash_screen.dart';
import '../screens/login_screen.dart';
import '../screens/main_screen.dart';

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

    // Main Screen (Houses Home, Appointments, Notifications, Profile via BottomNav)
    GetPage(
      name: Routes.MAIN,
      page: () => const MainScreen(),
      binding: BindingsBuilder(() {
        Get.lazyPut<DoctorController>(() => DoctorController());
        Get.lazyPut<AppointmentController>(() => AppointmentController());
        Get.lazyPut<NotificationController>(() => NotificationController());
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

    // Search Screen
    GetPage(
      name: Routes.SEARCH,
      page: () => const SearchScreen(),
      transition: Transition.rightToLeft,
    ),

    // History Screen
    GetPage(
      name: Routes.HISTORY,
      page: () => const HistoryScreen(),
      binding: BindingsBuilder(() {
        Get.lazyPut<AppointmentController>(() => AppointmentController());
      }),
      transition: Transition.rightToLeft,
    ),
  ];
}
