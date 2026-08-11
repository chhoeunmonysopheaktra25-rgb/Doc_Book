import 'package:get/get.dart';
import '../models/notification_model.dart';

class NotificationController extends GetxController {
  var notifications = <NotificationModel>[].obs;
  var isLoading = false.obs;

  /// 🟢 Computes unread notifications count reactively for badges and conditional UI
  int get unreadCount => notifications.where((item) => !item.isRead).length;

  @override
  void onInit() {
    super.onInit();
    fetchNotifications();
  }

  void fetchNotifications() async {
    isLoading.value = true;
    
    // Simulating API or Local DB fetch
    await Future.delayed(const Duration(milliseconds: 500));

    notifications.assignAll([
      NotificationModel(
        id: '1',
        title: 'Appointment Confirmed! 🎉',
        message: 'Your appointment with Dr. Sarah Connor is set for tomorrow at 10:00 AM.',
        timestamp: DateTime.now().subtract(const Duration(minutes: 30)),
        type: 'appointment',
        isRead: false,
      ),
      NotificationModel(
        id: '2',
        title: 'Upcoming Appointment ⏰',
        message: 'Reminder: Your appointment with Dr. John Doe starts in 3 hours.',
        timestamp: DateTime.now().subtract(const Duration(hours: 2)),
        type: 'reminder',
        isRead: false,
      ),
      NotificationModel(
        id: '3',
        title: 'System Update 🔔',
        message: 'We have updated our privacy policy. Tap to learn more.',
        timestamp: DateTime.now().subtract(const Duration(days: 1)),
        type: 'system',
        isRead: true,
      ),
    ]);

    isLoading.value = false;
  }

  void markAsRead(String id) {
    final index = notifications.indexWhere((item) => item.id == id);
    if (index != -1) {
      notifications[index].isRead = true;
      notifications.refresh(); // Triggers UI & badge updates
    }
  }

  void markAllAsRead() {
    for (var item in notifications) {
      item.isRead = true;
    }
    notifications.refresh(); // Triggers UI & badge updates
  }

  void deleteNotification(String id) {
    notifications.removeWhere((item) => item.id == id);
  }
}