class AppointmentModel {
  final String id;
  final String doctorId;
  final String doctorName;
  final String doctorAvatarUrl;
  final DateTime date;
  final String timeSlot;
  final String status;

  AppointmentModel({
    required this.id,
    required this.doctorId,
    required this.doctorName,
    required this.doctorAvatarUrl,
    required this.date,
    required this.timeSlot,
    required this.status,
  });

  // Convert to Map for SQLite
  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'doctorId': doctorId,
      'doctorName': doctorName,
      'doctorAvatarUrl': doctorAvatarUrl,
      'date': date.toIso8601String(), // 👈 Convert DateTime to String
      'timeSlot': timeSlot,
      'status': status,
    };

    // Only include ID if it can be parsed as a valid integer (existing records)
    final intId = int.tryParse(id);
    if (intId != null) {
      map['id'] = intId;
    }

    return map;
  }

  // Factory constructor from SQLite Map
  factory AppointmentModel.fromMap(Map<String, dynamic> map) {
    return AppointmentModel(
      id: map['id']?.toString() ?? '',
      doctorId: map['doctorId']?.toString() ?? '',
      doctorName: map['doctorName'] as String? ?? 'Doctor',
      doctorAvatarUrl: map['doctorAvatarUrl'] as String? ?? '',
      date: map['date'] != null
          ? DateTime.parse(map['date'] as String)
          : DateTime.now(),
      timeSlot: map['timeSlot'] as String? ?? '',
      status: map['status'] as String? ?? 'Upcoming',
    );
  }

  AppointmentModel copyWith({
    String? id,
    String? doctorId,
    String? doctorName,
    String? doctorAvatarUrl,
    DateTime? date,
    String? timeSlot,
    String? status,
  }) {
    return AppointmentModel(
      id: id ?? this.id,
      doctorId: doctorId ?? this.doctorId,
      doctorName: doctorName ?? this.doctorName,
      doctorAvatarUrl: doctorAvatarUrl ?? this.doctorAvatarUrl,
      date: date ?? this.date,
      timeSlot: timeSlot ?? this.timeSlot,
      status: status ?? this.status,
    );
  }
}