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
    final dynamic rawArgs = Get.arguments;
    if (rawArgs == null || rawArgs is! DoctorModel) {
      return Scaffold(
        appBar: AppBar(title: const Text('Error')),
        body: const Center(
          child: Text('Invalid doctor details provided.'),
        ),
      );
    }

    final DoctorModel doctor = rawArgs;
    final appointmentController = Get.find<AppointmentController>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Book Appointment',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.black87,
            fontSize: 18,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black87, size: 20),
          onPressed: () => Get.back(),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppConstants.paddingMedium),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _DoctorHeaderCard(doctor: doctor),
                    const SizedBox(height: 24),
                    const Text(
                      'Select Date',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 10),
                    _DatePickerTile(controller: appointmentController),
                    const SizedBox(height: 24),
                    const Text(
                      'Available Time Slots',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _TimeSlotSelector(controller: appointmentController),
                  ],
                ),
              ),
            ),
            _BottomBookingBar(doctor: doctor, controller: appointmentController),
          ],
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Sub-widgets for cleaner separation & performance optimization
// -----------------------------------------------------------------------------

class _DoctorHeaderCard extends StatelessWidget {
  final DoctorModel doctor;

  const _DoctorHeaderCard({required this.doctor});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(10),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: AppColors.border.withAlpha(150)),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: _buildAvatarImage(doctor.avatarUrl),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        doctor.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.amber.shade50,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.star_rounded, color: Colors.amber, size: 16),
                          const SizedBox(width: 2),
                          Text(
                            doctor.rating.toString(),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Colors.amber.shade900,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  doctor.specialty,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(Icons.location_on_outlined, size: 14, color: AppColors.textSecondary),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        doctor.location,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAvatarImage(String avatarUrl) {
    if (avatarUrl.isEmpty) return _avatarFallback();

    final isNetwork = avatarUrl.startsWith('http');
    return Image(
      image: isNetwork ? NetworkImage(avatarUrl) : AssetImage(avatarUrl) as ImageProvider,
      width: 70,
      height: 70,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => _avatarFallback(),
    );
  }

  Widget _avatarFallback() {
    return Container(
      width: 70,
      height: 70,
      color: AppColors.primaryLight,
      child: const Icon(Icons.person, color: AppColors.primary, size: 36),
    );
  }
}

class _DatePickerTile extends StatelessWidget {
  final AppointmentController controller;

  const _DatePickerTile({required this.controller});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();

    return Obx(() {
      final selectedDate = controller.selectedDate.value;
      
      // Ensure initialDate is not before now
      final initialPickerDate = (selectedDate != null && selectedDate.isAfter(now))
          ? selectedDate
          : now.add(const Duration(days: 1));

      return InkWell(
        onTap: () async {
          final picked = await showDatePicker(
            context: context,
            initialDate: initialPickerDate,
            firstDate: now,
            lastDate: now.add(const Duration(days: 30)),
            builder: (context, child) {
              return Theme(
                data: Theme.of(context).copyWith(
                  colorScheme: const ColorScheme.light(
                    primary: AppColors.primary,
                  ),
                ),
                child: child!,
              );
            },
          );
          if (picked != null) {
            controller.selectedDate.value = picked;
          }
        },
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selectedDate != null ? AppColors.primary : AppColors.border,
              width: selectedDate != null ? 1.5 : 1,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight.withAlpha(128),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.calendar_month_rounded,
                      size: 20,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    selectedDate == null
                        ? 'Select your appointment date'
                        : '${selectedDate.day.toString().padLeft(2, '0')}/${selectedDate.month.toString().padLeft(2, '0')}/${selectedDate.year}',
                    style: TextStyle(
                      fontWeight: selectedDate != null ? FontWeight.bold : FontWeight.normal,
                      color: selectedDate != null ? Colors.black87 : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: AppColors.textSecondary,
              ),
            ],
          ),
        ),
      );
    });
  }
}

class _TimeSlotSelector extends StatelessWidget {
  final AppointmentController controller;

  const _TimeSlotSelector({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: AppConstants.availableTimeSlots.map((slot) {
        return Obx(() {
          final isSelected = controller.selectedTimeSlot.value == slot;
          return ChoiceChip(
            label: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              child: Text(slot),
            ),
            selected: isSelected,
            selectedColor: AppColors.primary,
            backgroundColor: Colors.white,
            side: BorderSide(
              color: isSelected ? AppColors.primary : AppColors.border,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            labelStyle: TextStyle(
              color: isSelected ? Colors.white : Colors.black87,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              fontSize: 13,
            ),
            onSelected: (selected) {
              controller.selectedTimeSlot.value = selected ? slot : '';
            },
          );
        });
      }).toList(),
    );
  }
}

class _BottomBookingBar extends StatelessWidget {
  final DoctorModel doctor;
  final AppointmentController controller;

  const _BottomBookingBar({
    required this.doctor,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.paddingMedium),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(12),
            blurRadius: 10,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Obx(
        () => CustomButton(
          text: controller.isLoading.value ? 'Booking...' : 'Confirm Booking',
          onPressed: controller.isLoading.value
              ? null
              : () {
                  if (controller.selectedDate.value == null ||
                      controller.selectedTimeSlot.value.isEmpty) {
                    Get.snackbar(
                      'Selection Required',
                      'Please select both date and time slot before booking.',
                      snackPosition: SnackPosition.BOTTOM,
                      backgroundColor: Colors.red.shade100,
                      colorText: Colors.red.shade900,
                      margin: const EdgeInsets.all(16),
                      borderRadius: 12,
                      icon: const Icon(Icons.warning_amber_rounded, color: Colors.red),
                    );
                    return;
                  }

                  controller.bookAppointment(
                    doctorId: doctor.id,
                    doctorName: doctor.name,
                    doctorAvatarUrl: doctor.avatarUrl,
                    date: controller.selectedDate.value!,
                    timeSlot: controller.selectedTimeSlot.value,
                  );
                },
        ),
      ),
    );
  }
}