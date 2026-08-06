import 'package:doc_book/models/doctor.dart';
import 'package:doc_book/utils/app_colors.dart';
import 'package:doc_book/utils/app_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/appointment_controller.dart';
import '../../controllers/doctor_controller.dart';

class AppointmentScreen extends StatelessWidget {
  const AppointmentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppointmentController appointmentController =
        Get.find<AppointmentController>();
    final DoctorController doctorController = Get.find<DoctorController>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'My Appointments',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
      ),
      body: Obx(() {
        if (appointmentController.appointments.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.calendar_today_outlined,
                  size: 64,
                  color: Colors.grey[400],
                ),
                const SizedBox(height: 16),
                Text(
                  'No appointments booked yet.',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: appointmentController.appointments.length,
          itemBuilder: (context, index) {
            final appointment = appointmentController.appointments[index];

            // 1. រករៀបចំទិន្នន័យ Doctor ឱ្យត្រូវគ្នាជាមួយ Appointment
            DoctorModel? matchedDoctor;
            try {
              matchedDoctor = doctorController.doctors.firstWhere(
                (d) => d.id == appointment.doctorId,
              );
            } catch (_) {
              matchedDoctor = null;
            }

            // Fallback Data ករណីរកគ្រូពេទ្យក្នុង List មិនឃើញ
            matchedDoctor ??= DoctorModel(
              id: appointment.doctorId ?? '0',
              name: appointment.doctorName,
              specialty: 'General Specialist',
              avatarUrl: appointment.doctorAvatarUrl,
              rating: 4.8,
              reviewsCount: 120,
              bio: 'Experienced specialist practitioner.',
              location: 'Central Hospital',
              consultationFee: 50.0,
              categoryId: '1',
            );

            // 2. Format Date
            final dateStr = appointment.date is DateTime
                ? '${appointment.date.day}/${appointment.date.month}/${appointment.date.year}'
                : appointment.date.toString();

            final finalAvatarUrl = matchedDoctor.avatarUrl.isNotEmpty
                ? matchedDoctor.avatarUrl
                : appointment.doctorAvatarUrl;

            final apptDate = appointment.date is DateTime
                ? appointment.date
                : DateTime.now();

            return _AppointmentCard(
              doctorName: appointment.doctorName,
              doctorAvatarUrl: finalAvatarUrl,
              dateStr: dateStr,
              timeSlot: appointment.timeSlot,
              status: appointment.status,
              appointmentDate: apptDate,
              onTap: () {
                _showAppointmentDetailSheet(
                  context,
                  appointment: appointment,
                  doctor: matchedDoctor!,
                  dateStr: dateStr,
                  appointmentController: appointmentController,
                );
              },
            );
          },
        );
      }),
    );
  }

  // Bottom Sheet បង្ហាញព័ត៌មានលម្អិត + ប៊ូតុង Cancel Appointment
  void _showAppointmentDetailSheet(
    BuildContext context, {
    required dynamic appointment,
    required DoctorModel doctor,
    required String dateStr,
    required AppointmentController appointmentController,
  }) {
    // គណនា Status ដើម្បីដឹងថាត្រូវបង្ហាញប៊ូតុង Cancel ឬអត់
    final apptDate = appointment.date is DateTime
        ? appointment.date
        : DateTime.now();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final apptDateOnly = DateTime(apptDate.year, apptDate.month, apptDate.day);
    final isUpcoming =
        !apptDateOnly.isBefore(today) &&
        appointment.status.toLowerCase() != 'cancelled';

    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const Text(
              'Appointment Details',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: doctor.avatarUrl.startsWith('http')
                      ? Image.network(
                          doctor.avatarUrl,
                          width: 56,
                          height: 56,
                          fit: BoxFit.cover,
                        )
                      : Image.asset(
                          doctor.avatarUrl,
                          width: 56,
                          height: 56,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            width: 56,
                            height: 56,
                            color: AppColors.primaryLight,
                            child: const Icon(
                              Icons.person,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      doctor.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      doctor.specialty,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 12),
            _detailRow(Icons.calendar_today, 'Date', dateStr),
            const SizedBox(height: 10),
            _detailRow(Icons.access_time, 'Time', appointment.timeSlot),
            const SizedBox(height: 10),
            _detailRow(Icons.local_hospital, 'Hospital', doctor.location),
            const SizedBox(height: 10),
            _detailRow(Icons.info_outline, 'Status', appointment.status),
            const SizedBox(height: 24),

            // Action Buttons
            Row(
              children: [
                // ប្រសិនបើជា Upcoming Appointment នឹងបង្ហាញប៊ូតុង Cancel
                if (isUpcoming) ...[
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.red),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () {
                        Get.back(); // បិទ Bottom Sheet មុន
                        _showCancelDialog(
                          context,
                          appointment,
                          appointmentController,
                        );
                      },
                      child: const Text(
                        'Cancel',
                        style: TextStyle(
                          color: Colors.red,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                ],

                // Close Button
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: () => Get.back(),
                    child: const Text(
                      'Close',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  // Confirmation Dialog មុននឹងបោះបង់ Appointment
  void _showCancelDialog(
    BuildContext context,
    dynamic appointment,
    AppointmentController appointmentController,
  ) {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Cancel Appointment'),
        content: const Text(
          'Are you sure you want to cancel this appointment with doctor?',
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('No', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: () {
              // 📌 ហៅ Method លុប ឬបោះបង់ Appointment តាម Controller របស់អ្នក
              if (appointmentController.appointments.contains(appointment)) {
                appointmentController.appointments.remove(appointment);
              }
              Get.back(); // បិទ Dialog

              // បង្ហាញ SnackBar ជោគជ័យ
              Get.snackbar(
                'Cancelled',
                'Your appointment has been cancelled.',
                snackPosition: SnackPosition.BOTTOM,
                backgroundColor: Colors.red.withOpacity(0.9),
                colorText: Colors.white,
                margin: const EdgeInsets.all(16),
                duration: const Duration(seconds: 2),
              );
            },
            child: const Text(
              'Yes, Cancel',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailRow(IconData icon, String title, String value) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.primary),
        const SizedBox(width: 12),
        Text(
          title,
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 14),
        ),
        const Spacer(),
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
      ],
    );
  }
}

// Custom Appointment Card Component
class _AppointmentCard extends StatelessWidget {
  final String doctorName;
  final String doctorAvatarUrl;
  final String dateStr;
  final String timeSlot;
  final String status;
  final dynamic appointmentDate; // ទទួលយកបានទាំង DateTime និង String
  final VoidCallback onTap;

  const _AppointmentCard({
    super.key,
    required this.doctorName,
    required this.doctorAvatarUrl,
    required this.dateStr,
    required this.timeSlot,
    required this.status,
    required this.appointmentDate,
    required this.onTap,
  });

  // 📌 Logic Process Status ដោយស្វ័យប្រវត្តិ
  String get computedStatus {
    // 1. ប្រសិនបើ Status ត្រូវបាន Cancelled
    if (status.toLowerCase() == 'cancelled') {
      return 'Cancelled';
    }

    // 2. បម្លែង appointmentDate ទៅជា DateTime ឱ្យច្បាស់លាស់
    DateTime? parsedDate;
    if (appointmentDate is DateTime) {
      parsedDate = appointmentDate;
    } else if (appointmentDate is String) {
      parsedDate = DateTime.tryParse(appointmentDate);
    }

    // ប្រសិនបើ Parse ថ្ងៃខែមិនបានទេ ឱ្យវាចេញ Status ដើម
    if (parsedDate == null) {
      return status.isNotEmpty ? status : 'Upcoming';
    }

    // 3. យកតែ ឆ្នាំ ខែ ថ្ងៃ មកប្រៀបធៀប (កាត់ Time ចោល)
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final apptDay = DateTime(parsedDate.year, parsedDate.month, parsedDate.day);

    // 4. លក្ខខណ្ឌ Process Status
    if (apptDay.isBefore(today)) {
      return 'Completed'; // ផុតថ្ងៃណាត់ -> ទៅជា Completed
    } else {
      return 'Upcoming'; // ថ្ងៃនេះ ឬថ្ងៃមុខ -> Upcoming
    }
  }

  Color get _statusColor {
    switch (computedStatus.toLowerCase()) {
      case 'completed':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      default:
        return AppColors.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: _buildAvatar(doctorAvatarUrl),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  doctorName,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              // ✅ បង្ហាញ Computed Status ដែលបាន Process រួច
                              _StatusBadge(
                                status: computedStatus,
                                color: _statusColor,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Divider(height: 1, color: AppColors.border),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _InfoChip(
                      icon: Icons.calendar_today_rounded,
                      label: dateStr,
                    ),
                    const SizedBox(width: 12),
                    _InfoChip(icon: Icons.access_time_rounded, label: timeSlot),
                    const Spacer(),
                    const Icon(
                      Icons.chevron_right,
                      color: AppColors.textSecondary,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAvatar(String url) {
    if (url.isEmpty) return _avatarFallback();

    if (url.startsWith('http://') || url.startsWith('https://')) {
      return Image.network(
        url,
        width: 60,
        height: 60,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _avatarFallback(),
      );
    } else {
      return Image.asset(
        url,
        width: 60,
        height: 60,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _avatarFallback(),
      );
    }
  }

  Widget _avatarFallback() {
    return Container(
      width: 60,
      height: 60,
      color: AppColors.primaryLight,
      child: const Icon(Icons.person, color: AppColors.primary, size: 28),
    );
  }
}

Widget _buildAvatar(String url) {
  if (url.isEmpty) return _avatarFallback();

  if (url.startsWith('http://') || url.startsWith('https://')) {
    return Image.network(
      url,
      width: 60,
      height: 60,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => _avatarFallback(),
    );
  } else {
    return Image.asset(
      url,
      width: 60,
      height: 60,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => _avatarFallback(),
    );
  }
}

Widget _avatarFallback() {
  return Container(
    width: 60,
    height: 60,
    color: AppColors.primaryLight,
    child: const Icon(Icons.person, color: AppColors.primary, size: 28),
  );
}

class _StatusBadge extends StatelessWidget {
  final String status;
  final Color color;

  const _StatusBadge({required this.status, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _InfoChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.primary),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
