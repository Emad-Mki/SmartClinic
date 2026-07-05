class Appointment {
  final int? id;
  final int patientId;
  final int doctorId;
  final String appointmentDate;
  final String appointmentTime;
  final String status; // 'pending', 'confirmed', 'completed', 'cancelled'
  final String? doctorNotes;
  final String? patientNotes;
  
  // حقول مساعدة للعرض
  final String? patientName;
  final String? doctorName;
  final String? specialtyName;

  Appointment({
    this.id,
    required this.patientId,
    required this.doctorId,
    required this.appointmentDate,
    this.appointmentTime = '',
    this.status = 'pending',
    this.doctorNotes,
    this.patientNotes,
    this.patientName,
    this.doctorName,
    this.specialtyName,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'patient_id': patientId,
      'doctor_id': doctorId,
      'appointment_date': appointmentDate,
      'appointment_time': appointmentTime,
      'status': status,
      'doctor_notes': doctorNotes,
      'patient_notes': patientNotes,
    };
  }

  factory Appointment.fromMap(Map<String, dynamic> map) {
    return Appointment(
      id: map['id'],
      patientId: map['patient_id'],
      doctorId: map['doctor_id'],
      appointmentDate: map['appointment_date'],
      appointmentTime: map['appointment_time'] ?? '',
      status: map['status'],
      doctorNotes: map['doctor_notes'],
      patientNotes: map['patient_notes'],
      patientName: map['patient_name'],
      doctorName: map['doctor_name'],
      specialtyName: map['specialty_name'],
    );
  }
}
