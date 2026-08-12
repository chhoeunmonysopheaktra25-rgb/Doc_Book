import 'package:doc_book/data/database_helper.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/appointment.dart';

class AppointmentController extends GetxController {
  // បញ្ជី Observable រក្សាទុក Appointments ទាំងអស់សម្រាប់បង្ហាញលើ UI
  final appointments = <AppointmentModel>[].obs;
  
  // ស្ថានភាព Loading
  final isLoading = false.obs;

  // 🟢 ១. State Variables សម្រាប់ជ្រើសរើស Date និង TimeSlot នៅក្នុង Booking UI
  final selectedDate = Rx<DateTime>(DateTime.now());
  final selectedTimeSlot = ''.obs;

  @override
  void onInit() {
    super.onInit();
    // ទាញយកទិន្នន័យពី Local Database ភ្លាមៗពេល Controller ត្រូវបានបង្កើត
    loadAppointments();
  }

  // 🟢 ២. Helper Methods សម្រាប់ Update និង Reset State
  void updateSelectedDate(DateTime date) {
    selectedDate.value = date;
  }

  void updateSelectedTimeSlot(String timeSlot) {
    selectedTimeSlot.value = timeSlot;
  }

  void resetSelection() {
    selectedDate.value = DateTime.now();
    selectedTimeSlot.value = '';
  }

  // 🟢 ៣. Method សម្រាប់ពិនិត្យមើល Slot ដែលត្រូវគេកក់រួចសម្រាប់ Doctor ម្នាក់ៗ
  bool isSlotBooked({
    required String doctorId,
    required DateTime date,
    required String timeSlot,
  }) {
    return appointments.any((appointment) {
      // ពិនិត្យតែ Appointment ណាដែលមិនទាន់ Cancelled តែប៉ុណ្ណោះ
      final isSameDoctor = appointment.doctorId == doctorId;
      final isSameDate = appointment.date.year == date.year &&
          appointment.date.month == date.month &&
          appointment.date.day == date.day;
      final isSameSlot = appointment.timeSlot.trim().toLowerCase() == timeSlot.trim().toLowerCase();
      final isNotCancelled = appointment.status != 'Cancelled';

      return isSameDoctor && isSameDate && isSameSlot && isNotCancelled;
    });
  }

  // ៤. ទាញយក Appointments ទាំងអស់ចេញពី SQLite Database
  Future<void> loadAppointments() async {
    try {
      isLoading.value = true;
      final data = await DatabaseHelper.instance.getAllAppointments();
      appointments.assignAll(data);
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to load appointments: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.1),
        colorText: Colors.red,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // ៥. បង្កើត និងរក្សាទុក Appointment ថ្មី (Book Appointment)
  Future<bool> bookAppointment({
    required String doctorId,
    required String doctorName,
    String? doctorAvatarUrl,
    required DateTime date,
    required String timeSlot,
  }) async {
    // 🟢 Validation ការពារកក់ជាន់ម៉ោងលើ Doctor តែមួយ
    if (isSlotBooked(doctorId: doctorId, date: date, timeSlot: timeSlot)) {
      Get.snackbar(
        'Time Slot Unavailable',
        'This time slot has already been booked for Dr. $doctorName.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.amber.shade100,
        colorText: Colors.amber.shade900,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
        icon: const Icon(Icons.warning_amber_rounded, color: Colors.orange),
      );
      return false;
    }

    try {
      isLoading.value = true;

      // 🟢 មិនបាច់ដាក់ id ឬដាក់ id: null ដើម្បីឲ្យ SQLite បង្កើត ID Auto-increment
      final newAppointment = AppointmentModel(
        id: "null", 
        doctorId: doctorId,
        doctorName: doctorName,
        doctorAvatarUrl: doctorAvatarUrl ?? '',
        date: date,
        timeSlot: timeSlot,
        status: 'Upcoming',
      );

      // រក្សាទុកចូល SQLite Database
      final insertedId = await DatabaseHelper.instance.insertAppointment(newAppointment);

      if (insertedId > 0) {
        // Clear ជម្រើស date/time បន្ទាប់ពីកក់ជោគជ័យ
        resetSelection();

        // Refresh បញ្ជីទិន្នន័យឡើងវិញ
        await loadAppointments();

        Get.snackbar(
          'Success',
          'Appointment booked successfully!',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green.withOpacity(0.1),
          colorText: Colors.green,
          duration: const Duration(seconds: 2),
        );
        return true;
      } else {
        throw 'Failed to insert record';
      }
    } catch (e) {
      Get.snackbar(
        'Booking Failed',
        'Could not book appointment: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.1),
        colorText: Colors.red,
      );
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // ៦. បោះបង់ការណាត់ជួប (Cancel Appointment) - ធ្វើការ Update Status ទៅជា 'Cancelled'
  Future<void> cancelAppointment(dynamic id) async {
    try {
      int? targetId;
      if (id is int) {
        targetId = id;
      } else if (id is String) {
        targetId = int.tryParse(id);
      }

      if (targetId == null) {
        Get.snackbar(
          'Error',
          'Invalid appointment ID',
          snackPosition: SnackPosition.BOTTOM,
        );
        return;
      }

      // Update status ក្នុង Database
      await DatabaseHelper.instance.updateAppointmentStatus(targetId, 'Cancelled');
      
      // Refresh បញ្ជីទិន្នន័យឡើងវិញ
      await loadAppointments();

      Get.snackbar(
        'Cancelled',
        'Appointment has been cancelled.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange.withOpacity(0.1),
        colorText: Colors.orange,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to cancel appointment: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.1),
        colorText: Colors.red,
      );
    }
  }

  // ៧. លុប Appointment ចេញពី Database (Delete Permanent)
  Future<void> deleteAppointment(dynamic id) async {
    try {
      int? targetId;
      if (id is int) {
        targetId = id;
      } else if (id is String) {
        targetId = int.tryParse(id);
      }

      if (targetId != null) {
        await DatabaseHelper.instance.deleteAppointment(targetId);
        await loadAppointments();
      }
    } catch (e) {
      debugPrint('Error deleting appointment: $e');
    }
  }
}