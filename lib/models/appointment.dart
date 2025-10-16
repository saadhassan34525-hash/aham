class Appointment {
  final String id;
  final String doctorName;
  final DateTime date;
  final String time;
  final String status;

  Appointment({
    required this.id,
    required this.doctorName,
    required this.date,
    required this.time,
    this.status = 'Scheduled',
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'doctorName': doctorName,
      'date': date.toIso8601String(),
      'time': time,
      'status': status,
    };
  }

  factory Appointment.fromJson(Map<String, dynamic> json) {
    return Appointment(
      id: json['id'],
      doctorName: json['doctorName'],
      date: DateTime.parse(json['date']),
      time: json['time'],
      status: json['status'],
    );
  }
} 