enum AppointmentStatus { upcoming, completed, cancelled }

class AppointmentModel {
  final String id;
  final String doctorId;
  final String doctorName;
  final String doctorSpecialty;
  final String doctorAvatarUrl;
  final DateTime date;
  final String timeSlot;
  final AppointmentStatus status;

  AppointmentModel({
    required this.id,
    required this.doctorId,
    this.doctorName = '',
    this.doctorSpecialty = '',
    this.doctorAvatarUrl = '',
    required this.date,
    required this.timeSlot,
    this.status = AppointmentStatus.upcoming,
  });

  factory AppointmentModel.fromJson(Map<String, dynamic> json) {
    return AppointmentModel(
      id: json['id'] ?? '',
      doctorId: json['doctorId'] ?? '',
      doctorName: json['doctorName'] ?? '',
      doctorSpecialty: json['doctorSpecialty'] ?? '',
      doctorAvatarUrl: json['doctorAvatarUrl'] ?? '',
      date: DateTime.parse(json['date']),
      timeSlot: json['timeSlot'] ?? '',
      status: AppointmentStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => AppointmentStatus.upcoming,
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'doctorId': doctorId,
      'doctorName': doctorName,
      'doctorSpecialty': doctorSpecialty,
      'doctorAvatarUrl': doctorAvatarUrl,
      'date': date.toIso8601String(),
      'timeSlot': timeSlot,
      'status': status.name,
    };
  }
}