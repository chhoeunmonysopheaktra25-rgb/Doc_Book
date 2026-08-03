import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/navigation_controller.dart';
import '../controllers/notification_controller.dart';

class AppBottomNavigation extends StatelessWidget {
  const AppBottomNavigation({super.key});

  @override
  Widget build(BuildContext context) {
    final navController = Get.find<NavigationController>();
    final notificationController = Get.find<NotificationController>();

    return Obx(() => NavigationBar(
          selectedIndex: navController.selectedIndex.value,
          onDestinationSelected: navController.changeIndex,
          destinations: [
            const NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Home',
            ),
            const NavigationDestination(
              icon: Icon(Icons.calendar_today_outlined),
              selectedIcon: Icon(Icons.calendar_today),
              label: 'Appointments',
            ),
            NavigationDestination(
              icon: Obx(() => Badge(
                    label: Text('${notificationController.unreadCount}'),
                    isLabelVisible: notificationController.unreadCount > 0,
                    child: const Icon(Icons.notifications_outlined),
                  )),
              selectedIcon: Obx(() => Badge(
                    label: Text('${notificationController.unreadCount}'),
                    isLabelVisible: notificationController.unreadCount > 0,
                    child: const Icon(Icons.notifications),
                  )),
              label: 'Notifications',
            ),
            const NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Profile',
            ),
          ],
        ));
  }
}