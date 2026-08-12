import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/appointment_controller.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Find the injected AppointmentController
    final appointmentController = Get.find<AppointmentController>();

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('Appointment History'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0.5,
      ),
      body: Obx(() {
        // Filter appointments for history (Expired, Completed, or Cancelled)
        final historyList = appointmentController.appointments.where((appt) {
          final date = _parseDate(appt.date);
          final status = _getComputedStatus(appt.status?.toString(), date);
          return status != 'Upcoming';
        }).toList();

        if (historyList.isEmpty) {
          return const Center(
            child: Text(
              'No appointment history available.',
              style: TextStyle(color: Colors.grey, fontSize: 16),
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: historyList.length,
          itemBuilder: (context, index) {
            final item = historyList[index];

            return Dismissible(
              key: Key(item.id.toString()),
              direction: DismissDirection.endToStart, // Swipe right-to-left
              background: Container(
                margin: const EdgeInsets.symmetric(vertical: 6),
                padding: const EdgeInsets.only(right: 20),
                decoration: BoxDecoration(
                  color: Colors.redAccent,
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.centerRight,
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Icon(Icons.delete_outline, color: Colors.white, size: 28),
                    SizedBox(width: 8),
                    Text(
                      'Delete',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),

              // Show confirmation dialog before deleting
              confirmDismiss: (direction) async {
                return await Get.dialog<bool>(
                  AlertDialog(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    title: const Text('Confirm Deletion'),
                    content: Text(
                      'Are you sure you want to delete the appointment history with Dr. ${item.doctorName ?? "Doctor"}?',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Get.back(result: false),
                        child: const Text(
                          'Cancel',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.redAccent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        onPressed: () => Get.back(result: true),
                        child: const Text(
                          'Delete',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                );
              },

              // Execute action when dismissed
              onDismissed: (direction) {
                if (item.id != null) {
                  appointmentController.cancelAppointment(item.id);
                }
                Get.snackbar(
                  'Deleted',
                  'Deleted history for Dr. ${item.doctorName ?? "Doctor"}',
                  snackPosition: SnackPosition.BOTTOM,
                  duration: const Duration(seconds: 2),
                );
              },

              child: Card(
                elevation: 1,
                margin: const EdgeInsets.symmetric(vertical: 6),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFF1F5F9),
                    child: Icon(Icons.history, color: Colors.grey),
                  ),
                  title: Text(
                    'Dr. ${item.doctorName ?? "Doctor"}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      Text(
                        'Date: ${_formatDate(item.date)}',
                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                      if (item.timeSlot != null)
                        Text(
                          'Time: ${item.timeSlot}',
                          style: const TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                    ],
                  ),
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      _getComputedStatus(item.status?.toString(), _parseDate(item.date)),
                      style: const TextStyle(
                        color: Colors.red,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        );
      }),
    );
  }

  // Helpers
  static DateTime _parseDate(dynamic dateInput) {
    if (dateInput is DateTime) return dateInput;
    if (dateInput is String) {
      return DateTime.tryParse(dateInput) ?? DateTime.now();
    }
    return DateTime.now();
  }

  static String _formatDate(dynamic dateInput) {
    final date = _parseDate(dateInput);
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  static String _getComputedStatus(String? rawStatus, DateTime date) {
    if (rawStatus?.toLowerCase() == 'cancelled') return 'Cancelled';
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final apptDay = DateTime(date.year, date.month, date.day);
    return apptDay.isBefore(today) ? 'Expired' : 'Upcoming';
  }
}