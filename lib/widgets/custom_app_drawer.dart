import 'package:doc_book/controllers/auth_controller.dart';
import 'package:doc_book/routes/app_routes.dart';
import 'package:doc_book/utils/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CustomAppDrawer extends StatelessWidget {
  const CustomAppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();

    return Drawer(
      backgroundColor: Colors.white,
      child: Column(
        children: [
          // 1. User Profile Header
          Obx(
            () => UserAccountsDrawerHeader(
              decoration: const BoxDecoration(color: AppColors.primary),
              accountName: Text(
                authController.user?.name ?? 'Patient Name',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              accountEmail: Text(
                authController.user?.email ?? 'patient@gmail.com',
                style: const TextStyle(color: Colors.white70, fontSize: 13),
              ),
              currentAccountPicture: Padding(
                padding: const EdgeInsets.all(1.0),
                child: CircleAvatar(
                  backgroundColor: Colors.white,
                  child: Padding(
                    padding: const EdgeInsets.all(1.0),
                    child: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.primary, width: 2),
                      ),
                      child: CircleAvatar(
                        radius: 50,
                        backgroundImage: NetworkImage(
                          'https://i.pinimg.com/1200x/96/15/fe/9615fe3ed93cf4680847d503fa4e67fd.jpg',
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),

          // 2. Navigation Items List
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                _DrawerItem(
                  icon: Icons.person_outline_rounded,
                  title: 'My Profile',
                  onTap: () {
                    Get.back(); // បិទ Drawer
                    Get.toNamed(Routes.PROFILE);
                  },
                ),
                _DrawerItem(
                  icon: Icons.calendar_month_outlined,
                  title: 'My Appointments',
                  onTap: () {
                    Get.back();
                    Get.toNamed(Routes.APPOINTMENT);
                  },
                ),
                _DrawerItem(
                  icon: Icons.notifications_none_rounded,
                  title: 'Notifications',
                  onTap: () {
                    Get.back();
                    Get.toNamed(Routes.NOTIFICATIONS);
                  },
                ),
                _DrawerItem(
                  icon: Icons.account_balance_wallet_outlined,
                  title: 'Payment / Wallet',
                  onTap: () {
                    Get.back();
                    // Get.toNamed(Routes.PAYMENT);
                  },
                ),
                _DrawerItem(
                  icon: Icons.settings_outlined,
                  title: 'Settings',
                  onTap: () {
                    Get.back();
                    // Get.toNamed(Routes.SETTINGS);
                  },
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                _DrawerItem(
                  icon: Icons.help_outline_rounded,
                  title: 'Help & Support',
                  onTap: () {
                    Get.back();
                  },
                ),
              ],
            ),
          ),

          // 3. Footer Section (Logout & App Version)
          const Divider(height: 1),
          _DrawerItem(
            icon: Icons.logout_rounded,
            title: 'Logout',
            textColor: Colors.red,
            iconColor: Colors.red,
            onTap: () {
              Get.back();
              authController.logout();
            },
          ),
          const Padding(
            padding: EdgeInsets.only(bottom: 16.0, top: 8.0),
            child: Text(
              'App Version 1.0.0',
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}

// 📌 Reusable Widget សម្រាប់ Item នីមួយៗក្នុង Drawer
class _DrawerItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final Color textColor;
  final Color iconColor;

  const _DrawerItem({
    required this.icon,
    required this.title,
    required this.onTap,
    this.textColor = AppColors.textPrimary,
    this.iconColor = AppColors.primary,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: iconColor),
      title: Text(
        title,
        style: TextStyle(
          color: textColor,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
      ),
      onTap: onTap,
    );
  }
}
