import 'package:get/get.dart';
import '../models/appointment.dart';
import '../data/fake_appointments.dart';

class AppointmentController extends GetxController {
  final appointments = <AppointmentModel>[].obs;
  final selectedDate = Rxn<DateTime>();
  final selectedTimeSlot = ''.obs;

  @override
  void onInit() {
    super.onInit();
    fetchAppointments();
  }

  void fetchAppointments() {
    appointments.assignAll(fakeAppointments);
  }

  void bookAppointment({required String doctorId}) {
    if (selectedDate.value == null || selectedTimeSlot.value.isEmpty) {
      Get.snackbar('Error', 'Please select a date and time slot');
      return;
    }

    final newAppointment = AppointmentModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      doctorId: doctorId,
      date: selectedDate.value!,
      timeSlot: selectedTimeSlot.value,
    );

    appointments.add(newAppointment);
    Get.back(); // Close booking screen
    Get.snackbar('Success', 'Appointment booked successfully!');
  }
}