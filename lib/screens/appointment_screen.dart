import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/appointment_controller.dart';
import '../data/fake_doctors.dart';
import '../models/doctor.dart'; // 📌 Import Doctor Model
import '../utils/app_colors.dart';
import '../utils/app_constants.dart';

class AppointmentScreen extends StatelessWidget {
  const AppointmentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // 💡 កែប្រែ Controller Retrieval ឱ្យស្អាត
    final appointmentController = Get.find<AppointmentController>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'My Appointments',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        elevation: 0,
        backgroundColor: AppColors.background,
        foregroundColor: Colors.black87,
      ),
      body: Obx(() {
        if (appointmentController.appointments.isEmpty) {
          return const _EmptyState();
        }

        return ListView.builder(
          padding: const EdgeInsets.all(AppConstants.paddingMedium),
          itemCount: appointmentController.appointments.length,
          itemBuilder: (context, index) {
            final appointment = appointmentController.appointments[index];

            final rawId = appointment.id.toString();
            final displayId = rawId.length >= 5 ? rawId.substring(0, 5) : rawId;

            final appointmentDate = appointment.date;
            final dateStr = '${appointmentDate.day}/${appointmentDate.month}/${appointmentDate.year}';

            // 📌 ស្វែងរក Doctor ក្នុង fakeDoctors
            final matchedDoctor = fakeDoctors.firstWhereOrNull(
              (doc) => doc.name.toLowerCase() == appointment.doctorName.toLowerCase(),
            );

            String finalAvatarUrl = appointment.doctorAvatarUrl;
            if (matchedDoctor != null && matchedDoctor.avatarUrl.isNotEmpty) {
              finalAvatarUrl = matchedDoctor.avatarUrl;
            } else if (finalAvatarUrl.isEmpty && fakeDoctors.isNotEmpty) {
              finalAvatarUrl = fakeDoctors.first.avatarUrl;
            }

            return _AppointmentCard(
              displayId: displayId,
              doctorName: appointment.doctorName,
              doctorAvatarUrl: finalAvatarUrl,
              dateStr: dateStr,
              timeSlot: appointment.timeSlot,
              status: appointment.status,
              doctor: matchedDoctor, // 📌 Pass doctor object ទៅរៀបចំ Tap Event
              onTap: () {
                if (matchedDoctor != null) {
                  // Navigate ទៅកាន់ Doctor Detail
                  Get.toNamed('/doctor-detail', arguments: matchedDoctor);
                }
              },
            );
          },
        );
      }),
    );
  }
}

class _AppointmentCard extends StatelessWidget {
  final String displayId;
  final String doctorName;
  final String doctorAvatarUrl;
  final String dateStr;
  final String timeSlot;
  final String status;
  final DoctorModel? doctor;
  final VoidCallback? onTap;

  const _AppointmentCard({
    required this.displayId,
    required this.doctorName,
    required this.doctorAvatarUrl,
    required this.dateStr,
    required this.timeSlot,
    required this.status,
    this.doctor,
    this.onTap,
  });

  Color get _statusColor {
    switch (status.toLowerCase()) {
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
            color: Colors.black.withOpacity(0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      // 💡 បន្ថែម Material + InkWell ដើម្បីឱ្យចុចបាន (Ripple Effect)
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
                    // ---------- Doctor Image ----------
                    ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: _buildAvatar(doctorAvatarUrl),
                    ),
                    const SizedBox(width: 12),

                    // ---------- Info ----------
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
                              _StatusBadge(status: status, color: _statusColor),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '#$displayId',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Divider(height: 1, color: AppColors.border),
                const SizedBox(height: 12),

                // ---------- Date / Time Row ----------
                Row(
                  children: [
                    _InfoChip(icon: Icons.calendar_today_rounded, label: dateStr),
                    const SizedBox(width: 10),
                    _InfoChip(icon: Icons.access_time_rounded, label: timeSlot),
                    const Spacer(),
                    const Icon(Icons.chevron_right, color: AppColors.textSecondary),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // 💡 Helper Smart Avatar Loader (គាំទ្រទាំង Network & Asset)
  Widget _buildAvatar(String url) {
    if (url.isEmpty) return _avatarFallback();

    if (url.startsWith('http://') || url.startsWith('https://')) {
      return Image.network(
        url,
        width: 64,
        height: 64,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _avatarFallback(),
      );
    } else {
      return Image.asset(
        url,
        width: 64,
        height: 64,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _avatarFallback(),
      );
    }
  }

  Widget _avatarFallback() {
    return Container(
      width: 64,
      height: 64,
      color: AppColors.primaryLight,
      child: const Icon(Icons.person, color: AppColors.primary, size: 30),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String status;
  final Color color;

  const _StatusBadge({required this.status, required this.color});


  @override
  Widget build(BuildContext context) {
    final formattedStatus = status.isNotEmpty
        ? status[0].toUpperCase() + status.substring(1)
        : 'Upcoming';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        formattedStatus,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: color,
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
        Icon(icon, size: 14, color: AppColors.textSecondary),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              color: AppColors.primaryLight,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.event_busy_rounded,
              size: 42,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'No appointments yet',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          const Text(
            'Book a doctor to see it here.',
            style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}