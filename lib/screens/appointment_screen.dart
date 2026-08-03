import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/appointment_controller.dart';
import '../utils/app_colors.dart';
import '../utils/app_constants.dart';

class AppointmentScreen extends StatelessWidget {
  const AppointmentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appointmentController = Get.find<AppointmentController>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title:  Text('My Appointments'), elevation: 0),
      body: Obx(() {
        if (appointmentController.appointments.isEmpty) {
          return  Center(child: Text('No appointments booked yet.'));
        }

        return ListView.builder(
          padding:  EdgeInsets.all(AppConstants.paddingMedium),
          itemCount: appointmentController.appointments.length,
          itemBuilder: (context, index) {
            final appointment = appointmentController.appointments[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppConstants.radiusMedium)),
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: AppColors.primaryLight,
                  child: Icon(Icons.event, color: AppColors.primary),
                ),
                title: Text('Appointment #${appointment.id.substring(0, 5)}'),
                subtitle: Text(
                  'Date: ${appointment.date.day}/${appointment.date.month}/${appointment.date.year}\nTime: ${appointment.timeSlot}',
                ),
                isThreeLine: true,
                trailing: const Icon(Icons.chevron_right),
              ),
            );
          },
        );
      }),
    );
  }
}