class Appointment {
  int? id;
  int patientId;
  int doctorId;
  String appointmentDate; // ISO string
  String status; // pending, confirmed, completed, cancelled
  String? doctorNotes;

  Appointment({
    this.id,
    required this.patientId,
    required this.doctorId,
    required this.appointmentDate,
    required this.status,
    this.doctorNotes,
  });

  factory Appointment.fromMap(Map<String, dynamic> m) => Appointment(
        id: m['id'] as int?,
        patientId: m['patient_id'] as int,
        doctorId: m['doctor_id'] as int,
        appointmentDate: m['appointment_date'] as String,
        status: m['status'] as String,
        doctorNotes: m['doctor_notes'] as String?,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'patient_id': patientId,
        'doctor_id': doctorId,
        'appointment_date': appointmentDate,
        'status': status,
        'doctor_notes': doctorNotes,
      };
}
