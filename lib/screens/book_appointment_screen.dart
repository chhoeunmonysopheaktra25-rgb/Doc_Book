import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/appointment_controller.dart';
import '../models/doctor.dart';
import '../utils/app_colors.dart';
import '../utils/app_constants.dart';
import '../widgets/custom_button.dart';

class BookAppointmentScreen extends StatelessWidget {
  const BookAppointmentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // ចាប់យកទិន្នន័យ Doctor ដែលបោះមកតាម Arguments
    final DoctorModel doctor = Get.arguments as DoctorModel;
    final appointmentController = Get.find<AppointmentController>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Book Appointment'),
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppConstants.paddingMedium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 📌 1. BANNED / CARD បង្ហាញព័ត៌មាន Doctor ឱ្យបានស្អាត
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: doctor.avatarUrl.startsWith('http')
                        ? Image.network(
                            doctor.avatarUrl,
                            width: 60,
                            height: 60,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => _avatarFallback(),
                          )
                        : Image.asset(
                            doctor.avatarUrl,
                            width: 60,
                            height: 60,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => _avatarFallback(),
                          ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          doctor.name,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          doctor.specialty,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // 📌 2. Select Date Button
            const Text('Select Date', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Obx(
              () => InkWell(
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: appointmentController.selectedDate.value ??
                        DateTime.now().add(const Duration(days: 1)),
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 30)),
                  );
                  if (picked != null) {
                    appointmentController.selectedDate.value = picked;
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        appointmentController.selectedDate.value == null
                            ? 'Tap to select date'
                            : '${appointmentController.selectedDate.value!.day}/${appointmentController.selectedDate.value!.month}/${appointmentController.selectedDate.value!.year}',
                        style: const TextStyle(fontWeight: FontWeight.w500),
                      ),
                      const Icon(Icons.calendar_today_outlined, size: 20, color: AppColors.primary),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // 📌 3. Select Time Slot
            const Text('Available Time Slots', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: AppConstants.availableTimeSlots.map((slot) {
                return Obx(() {
                  final isSelected = appointmentController.selectedTimeSlot.value == slot;
                  return ChoiceChip(
                    label: Text(slot),
                    selected: isSelected,
                    selectedColor: AppColors.primary,
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : AppColors.textPrimary,
                    ),
                    onSelected: (selected) {
                      appointmentController.selectedTimeSlot.value = selected ? slot : '';
                    },
                  );
                });
              }).toList(),
            ),

            const Spacer(),

            // 📌 4. Confirm Booking Button
            Obx(() => CustomButton(
                  text: appointmentController.isLoading.value ? 'Booking...' : 'Confirm Booking',
                  onPressed: appointmentController.isLoading.value
                      ? null
                      : () {
                          // បើមិនទាន់ជ្រើសរើស Date ឬ Time ឱ្យបង្ហាញ Warning
                          if (appointmentController.selectedDate.value == null ||
                              appointmentController.selectedTimeSlot.value.isEmpty) {
                            Get.snackbar(
                              'Warning',
                              'Please select both date and time slot.',
                              snackPosition: SnackPosition.BOTTOM,
                              backgroundColor: Colors.amber.shade100,
                            );
                            return;
                          }

                          // 💡 FIX ត្រង់នេះ៖ បោះ Doctor Model ទាំងមូលទៅកាន់ Controller 
                          // ដើម្បីឱ្យវា Save ឈ្មោះ និង រូបថតរបស់ Doctor ដែលបានជ្រើសរើសត្រឹមត្រូវ
                          appointmentController.bookAppointment(
                            doctorId: doctor.id,
                            doctorName: doctor.name,
                            doctorAvatarUrl: doctor.avatarUrl,
                          );
                        },
                )),
          ],
        ),
      ),
    );
  }

  Widget _avatarFallback() {
    return Container(
      width: 60,
      height: 60,
      color: AppColors.primaryLight,
      child: const Icon(Icons.person, color: AppColors.primary, size: 30),
    );
  }
}