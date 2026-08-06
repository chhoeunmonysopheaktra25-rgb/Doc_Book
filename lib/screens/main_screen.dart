import 'package:doc_book/screens/appointment_screen.dart';
import 'package:doc_book/screens/chatbot_screen.dart';
import 'package:doc_book/screens/home_screen.dart';
import 'package:doc_book/screens/notivigation/notification_screen.dart';
import 'package:doc_book/screens/profile_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/navigation_controller.dart';
import '../widgets/bottom_navigation.dart';

// Import Tab Screens

class MainScreen extends StatelessWidget {
  const MainScreen({super.key});

  // The 4 main screens matching the Bottom Navigation tabs
  final List<Widget> _screens = const [
    HomeScreen(),
    AppointmentScreen(),
     ChatBotScreen(),       // Index 2 (AI Bot)
    NotificationScreen(),
    
    ProfileScreen(),
  ];
  @override
  Widget build(BuildContext context) {
    final NavigationController navController = Get.find<NavigationController>();

    return Scaffold(
      body: Obx(
        () => IndexedStack(
          index: navController.selectedIndex.value,
          children: _screens,
        ),
      ),
      bottomNavigationBar: const AppBottomNavigation(),
    );
  }
}