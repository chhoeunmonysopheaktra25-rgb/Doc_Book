import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/appointment.dart';

class AppointmentController extends GetxController {
  // ✅ 1. RxList សម្រាប់រក្សាទុកបញ្ជី Appointments (រាល់ពេល add ទិន្នន័យ UI នឹង Update ភ្លាម)
  final RxList<AppointmentModel> appointments = <AppointmentModel>[].obs;

  // State សម្រាប់ជ្រើសរើស កាលបរិច្ឆេទ និង ម៉ោង
  final Rxn<DateTime> selectedDate = Rxn<DateTime>();
  final RxString selectedTimeSlot = ''.obs;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    // អាចទាញយកទិន្នន័យដំបូង ឬ Dummy Data នៅទីនេះប្រសិនបើចង់
    _loadInitialAppointments();
  }

  /// មុខងារសម្រាប់កក់ Appointment ថ្មី
  Future<void> bookAppointment({
    required String doctorId,
    String? doctorName,
    String? doctorAvatarUrl,
  }) async {
    // ពិនិត្យមើលថាតើបានជ្រើសរើស Date និង Time Slot ហើយឬនៅ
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

    try {
      isLoading.value = true;

      // រង់ចាំ ២ វិនាទី (Simulate API Call)
      await Future.delayed(const Duration(seconds: 1));

      // ✅ 2. បង្កើត Object AppointmentModel ថ្មី
      final newAppointment = AppointmentModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(), // បង្កើត ID បណ្ដោះអាសន្ន
        doctorId: doctorId,
        doctorName: doctorName ?? 'Dr. Medical Expert',
        doctorAvatarUrl: doctorAvatarUrl ?? '',
        date: selectedDate.value!,
        timeSlot: selectedTimeSlot.value,
        status: 'Upcoming',
      );

      // ✅ 3. បន្ថែមចូលក្នុង List (ដើម្បីឲ្យ Obx នៅ AppointmentScreen ដឹង និង Update)
      appointments.add(newAppointment);

      // ✅ 4. Clear/Reset Value មកដើមវិញ
      resetSelection();

      // ✅ 5. ត្រឡប់ទៅ Screen មុន (ត្រឡប់ចេញពី BookAppointmentScreen)
      Get.back();

      // បង្ហាញការជូនដំណឹងជោគជ័យ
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

  /// (Optional) មុខងារ Cancel Appointment ប្រសិនបើអ្នកប្រើប្រាស់ចង់លុប
  void cancelAppointment(String id) {
    appointments.removeWhere((item) => item.id == id);
    Get.snackbar(
      'Cancelled',
      'Appointment has been cancelled.',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  /// Dummy Data ដំបូងសម្រាប់តេស្ត
  void _loadInitialAppointments() {
    // អ្នកអាចបន្ថែម Dummy Data ដំបូងនៅទីនេះប្រសិនបើចង់តេស្ត UI មុនពេលកក់
  }
}