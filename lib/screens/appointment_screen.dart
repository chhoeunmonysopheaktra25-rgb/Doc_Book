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
    final appointmentController = Get.find<AppointmentController>();
    final doctorController = Get.find<DoctorController>();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text(
            'My Appointments',
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black),
          ),
          backgroundColor: Colors.white,
          elevation: 0.5,
          bottom: const TabBar(
            labelColor: AppColors.primary,
            unselectedLabelColor: Colors.grey,
            indicatorColor: AppColors.primary,
            tabs: [
              Tab(text: 'Upcoming'),
              Tab(text: 'History'),
            ],
          ),
        ),
        body: Obx(() {
          final allAppointments = appointmentController.appointments;

          // Categorize appointments based on expiration and status
          final upcomingAppointments = allAppointments.where((appt) {
            final date = _parseDate(appt.date);
            final status = _getComputedStatus(appt.status?.toString(), date);
            return status == 'Upcoming';
          }).toList();

          final historyAppointments = allAppointments.where((appt) {
            final date = _parseDate(appt.date);
            final status = _getComputedStatus(appt.status?.toString(), date);
            return status != 'Upcoming'; // 'Completed' or 'Cancelled'
          }).toList();

          return TabBarView(
            children: [
              // 1. Upcoming Appointments Tab
              _buildAppointmentList(
                context,
                appointments: upcomingAppointments,
                doctorController: doctorController,
                appointmentController: appointmentController,
                isHistory: false,
              ),

              // 2. History Appointments Tab (With Dismissible Delete)
              _buildAppointmentList(
                context,
                appointments: historyAppointments,
                doctorController: doctorController,
                appointmentController: appointmentController,
                isHistory: true,
              ),
            ],
          );
        }),
      ),
    );
  }

  // Helper Widget to Build List Views for Both Tabs
  Widget _buildAppointmentList(
    BuildContext context, {
    required List<dynamic> appointments,
    required DoctorController doctorController,
    required AppointmentController appointmentController,
    required bool isHistory,
  }) {
    if (appointments.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isHistory ? Icons.history : Icons.calendar_today_outlined,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              isHistory
                  ? 'No appointment history found.'
                  : 'No upcoming appointments.',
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
      itemCount: appointments.length,
      itemBuilder: (context, index) {
        final appointment = appointments[index];

        // Match doctor details
        final doctor = doctorController.doctors.firstWhere(
          (d) => d.id == appointment.doctorId,
          orElse: () => DoctorModel(
            id: appointment.doctorId ?? '',
            name: appointment.doctorName ?? 'Unknown Doctor',
            specialty: 'General Specialist',
            avatarUrl: appointment.doctorAvatarUrl ?? '',
            rating: 4.8,
            reviewsCount: 120,
            bio: 'Experienced specialist practitioner.',
            location: 'Central Hospital',
            consultationFee: 50.0,
            categoryId: '1',
          ),
        );

        final date = _parseDate(appointment.date);
        final dateStr =
            '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
        final avatarUrl = doctor.avatarUrl.isNotEmpty
            ? doctor.avatarUrl
            : (appointment.doctorAvatarUrl ?? '');

        final cardWidget = _buildAppointmentCard(
          context,
          appointment: appointment,
          doctor: doctor,
          avatarUrl: avatarUrl,
          dateStr: dateStr,
          date: date,
          controller: appointmentController,
        );

        // Standard card for Upcoming Tab
        if (!isHistory) return cardWidget;

        // Dismissible wrapper for History Tab (Swipe to Delete)
        return Dismissible(
          key: Key(appointment.id.toString()),
          direction: DismissDirection.endToStart,
          background: Container(
            margin: const EdgeInsets.only(bottom: 14),
            padding: const EdgeInsets.only(right: 20),
            decoration: BoxDecoration(
              color: Colors.redAccent,
              borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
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
          confirmDismiss: (direction) async {
            return await Get.dialog<bool>(
              AlertDialog(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                title: const Text('Confirm Deletion'),
                content: Text(
                  'Are you sure you want to delete the history for Dr. ${appointment.doctorName ?? doctor.name}?',
                ),
                actions: [
                  TextButton(
                    onPressed: () => Get.back(result: false),
                    child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    onPressed: () => Get.back(result: true),
                    child: const Text('Delete', style: TextStyle(color: Colors.white)),
                  ),
                ],
              ),
            );
          },
          onDismissed: (direction) {
            if (appointment.id != null) {
              // Trigger your controller's delete method
              appointmentController.cancelAppointment(appointment.id);
            }
            Get.snackbar(
              'Deleted',
              'Appointment history deleted successfully.',
              snackPosition: SnackPosition.BOTTOM,
              duration: const Duration(seconds: 2),
            );
          },
          child: cardWidget,
        );
      },
    );
  }

  // Appointment Card Builder
  Widget _buildAppointmentCard(
    BuildContext context, {
    required dynamic appointment,
    required DoctorModel doctor,
    required String avatarUrl,
    required String dateStr,
    required DateTime date,
    required AppointmentController controller,
  }) {
    final status = _getComputedStatus(appointment.status?.toString(), date);
    final statusColor = _getStatusColor(status);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(10),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
          onTap: () => _showAppointmentDetailSheet(
            context,
            appointment: appointment,
            doctor: doctor,
            dateStr: dateStr,
            controller: controller,
          ),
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
                      child: _buildAvatarImage(avatarUrl, size: 60),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              appointment.doctorName ?? doctor.name,
                              style: const TextStyle(
                                  fontSize: 15, fontWeight: FontWeight.bold),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          _buildStatusBadge(status, statusColor),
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
                    _buildInfoChip(Icons.calendar_today_rounded, dateStr),
                    const SizedBox(width: 12),
                    _buildInfoChip(
                        Icons.access_time_rounded, appointment.timeSlot ?? ''),
                    const Spacer(),
                    const Icon(Icons.chevron_right,
                        color: AppColors.textSecondary),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Appointment Detail Bottom Sheet
  void _showAppointmentDetailSheet(
    BuildContext context, {
    required dynamic appointment,
    required DoctorModel doctor,
    required String dateStr,
    required AppointmentController controller,
  }) {
    final apptDate = _parseDate(appointment.date);
    final now = DateTime.now();
    final isUpcoming =
        !apptDate.isBefore(DateTime(now.year, now.month, now.day)) &&
            (appointment.status?.toString().toLowerCase() != 'cancelled');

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
                    borderRadius: BorderRadius.circular(10)),
              ),
            ),
            const Text('Appointment Details',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: _buildAvatarImage(doctor.avatarUrl, size: 56),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        doctor.name,
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold),
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        doctor.specialty,
                        style: const TextStyle(
                            color: AppColors.textSecondary, fontSize: 13),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 12),
            _detailRow(Icons.calendar_today, 'Date', dateStr),
            const SizedBox(height: 10),
            _detailRow(Icons.access_time, 'Time',
                appointment.timeSlot?.toString() ?? ''),
            const SizedBox(height: 10),
            _detailRow(Icons.local_hospital, 'Hospital', doctor.location),
            const SizedBox(height: 10),
            _detailRow(
                Icons.info_outline,
                'Status',
                _getComputedStatus(
                    appointment.status?.toString(), apptDate)),
            const SizedBox(height: 24),
            Row(
              children: [
                if (isUpcoming) ...[
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.red),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                      onPressed: () {
                        Get.back();
                        _showCancelDialog(context, appointment, controller);
                      },
                      child: const Text('Cancel',
                          style: TextStyle(
                              color: Colors.red, fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                    onPressed: () => Get.back(),
                    child: const Text('Close',
                        style: TextStyle(color: Colors.white)),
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

  // Cancel Confirmation Dialog
  void _showCancelDialog(BuildContext context, dynamic appointment,
      AppointmentController controller) {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Cancel Appointment'),
        content: const Text(
            'Are you sure you want to cancel this appointment with the doctor?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('No', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () {
              if (appointment.id != null) {
                controller.cancelAppointment(appointment.id);
              }
              Get.back();
            },
            child: const Text('Yes, Cancel',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // Helper Methods
  DateTime _parseDate(dynamic dateInput) {
    if (dateInput is DateTime) return dateInput;
    if (dateInput is String) {
      return DateTime.tryParse(dateInput) ?? DateTime.now();
    }
    return DateTime.now();
  }

  String _getComputedStatus(String? rawStatus, DateTime date) {
    if (rawStatus?.toLowerCase() == 'cancelled') return 'Cancelled';
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final apptDay = DateTime(date.year, date.month, date.day);
    return apptDay.isBefore(today) ? 'Expired' : 'Upcoming';
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return Colors.green;
      case 'expired':
        return Colors.orange;
      case 'cancelled':
        return Colors.red;
      default:
        return AppColors.primary;
    }
  }

  Widget _buildStatusBadge(String status, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withAlpha(25),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style:
            TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String label) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.primary),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500),
        ),
      ],
    );
  }

  Widget _detailRow(IconData icon, String title, String value) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.primary),
        const SizedBox(width: 12),
        Text(title,
            style:
                const TextStyle(color: AppColors.textSecondary, fontSize: 14)),
        const Spacer(),
        Text(value,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
      ],
    );
  }

  Widget _buildAvatarImage(String url, {double size = 60}) {
    Widget fallback() => Container(
          width: size,
          height: size,
          color: AppColors.primaryLight,
          child:
              Icon(Icons.person, color: AppColors.primary, size: size * 0.5),
        );

    if (url.isEmpty) return fallback();

    return url.startsWith('http')
        ? Image.network(url,
            width: size,
            height: size,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => fallback())
        : Image.asset(url,
            width: size,
            height: size,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => fallback());
  }
}