import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/appointment.dart';

class AppointmentController extends GetxController {
  // ✅ RxList សម្រាប់រក្សាទុកបញ្ជី Appointments
  final RxList<AppointmentModel> appointments = <AppointmentModel>[].obs;

  // State សម្រាប់ជ្រើសរើស កាលបរិច្ឆេទ និង ម៉ោង
  final Rxn<DateTime> selectedDate = Rxn<DateTime>();
  final RxString selectedTimeSlot = ''.obs;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    _loadInitialAppointments();
  }

  /// មុខងារសម្រាប់កក់ Appointment ថ្មី
  Future<void> bookAppointment({
    required String doctorId,
    String? doctorName,
    String? doctorAvatarUrl,
  }) async {
    // 1. ពិនិត្យមើលថាតើបានជ្រើសរើស Date និង Time Slot ហើយឬនៅ
    if (selectedDate.value == null || selectedTimeSlot.value.isEmpty) {
      Get.snackbar(
        'Missing Information',
        'Please select both date and time slot.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.amber.shade100,
        colorText: Colors.amber.shade900,
      );
      return;
    }

    // ✅ 2. ពិនិត្យមើលការកក់ស្ទួន (កក់បានច្រើនដងក្នុង១ថ្ងៃ ឱ្យតែម៉ោង/TimeSlot ខុសគ្នា)
    final bool isAlreadyBooked = appointments.any((item) {
      final isSameDoctor = item.doctorId == doctorId;
      final isSameDate = item.date.year == selectedDate.value!.year &&
          item.date.month == selectedDate.value!.month &&
          item.date.day == selectedDate.value!.day;
      final isSameTimeSlot = item.timeSlot == selectedTimeSlot.value;

      return isSameDoctor && isSameDate && isSameTimeSlot;
    });

    if (isAlreadyBooked) {
      Get.snackbar(
        'Slot Occupied',
        'You have already booked this doctor at this specific time slot.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange.shade100,
        colorText: Colors.orange.shade900,
      );
      return;
    }

    try {
      isLoading.value = true;

      // Simulate API Delay
      await Future.delayed(const Duration(seconds: 1));

      // 3. បង្កើត Object AppointmentModel ថ្មី
      final newAppointment = AppointmentModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        doctorId: doctorId,
        doctorName: doctorName ?? 'Dr. Medical Expert',
        doctorAvatarUrl: doctorAvatarUrl ?? '',
        date: selectedDate.value!,
        timeSlot: selectedTimeSlot.value,
        status: 'Upcoming',
      );

      // 4. បន្ថែមចូលក្នុង List
      appointments.add(newAppointment);

      // 5. Clear / Reset Value មកដើមវិញ
      resetSelection();

      // 6. ត្រឡប់ទៅ Screen មុន
      Get.back();

      // ជូនដំណឹងជោគជ័យ
      Get.snackbar(
        'Success',
        'Appointment booked successfully!',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.shade100,
        colorText: Colors.green.shade900,
        margin: const EdgeInsets.all(12),
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to book appointment: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade100,
        colorText: Colors.red.shade900,
      );
    } finally {
      isLoading.value = false;
    }
  }

  /// មុខងារ Reset តម្លៃជ្រើសរើស កាលបរិច្ឆេទ និង ម៉ោង មកដើមវិញ
  void resetSelection() {
    selectedDate.value = null;
    selectedTimeSlot.value = '';
  }

  /// មុខងារ Cancel Appointment
  void cancelAppointment(String id) {
    appointments.removeWhere((item) => item.id == id);
    Get.snackbar(
      'Cancelled',
      'Appointment has been cancelled.',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  /// Dummy Data ដំបូងសម្រាប់តេស្ត
  void _loadInitialAppointments() {}
}