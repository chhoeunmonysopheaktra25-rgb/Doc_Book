import 'package:get/get.dart';

class NotificationModel {
  final String id;
  final String title;
  final String body;
  final DateTime time;
  bool isRead;

  NotificationModel({
    required this.id,
    required this.title,
    required this.body,
    required this.time,
    this.isRead = false,
  });
}

class NotificationController extends GetxController {
  final notifications = <NotificationModel>[].obs;

  int get unreadCount => notifications.where((n) => !n.isRead).length;

  @override
  void onInit() {
    super.onInit();
    fetchNotifications();
  }

  void fetchNotifications() {
    notifications.assignAll([
      NotificationModel(
        id: '1',
        title: 'Appointment Confirmed',
        body: 'Your appointment with Dr. Sarah Jenkins is set for tomorrow at 10:00 AM.',
        time: DateTime.now().subtract(const Duration(hours: 1)),
      ),
      NotificationModel(
        id: '2',
        title: 'Reminder',
        body: 'Don\'t forget to complete your health profile details.',
        time: DateTime.now().subtract(const Duration(hours: 5)),
        isRead: true,
      ),
    ]);
  }

  void markAsRead(String id) {
    final index = notifications.indexWhere((n) => n.id == id);
    if (index != -1) {
      notifications[index].isRead = true;
      notifications.refresh();
    }
  }

  void markAllAsRead() {
    for (var notification in notifications) {
      notification.isRead = true;
    }
    notifications.refresh();
  }
}