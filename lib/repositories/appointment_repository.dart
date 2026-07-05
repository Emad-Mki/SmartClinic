import '../database/database_helper.dart';
import '../database/database_schema.dart';
import '../models/appointment.dart';

class AppointmentRepository {
  final dbHelper = DatabaseHelper.instance;

  Future<int> createAppointment(Appointment appt) async {
    final db = await dbHelper.db;
    return await db.insert(tableAppointments, appt.toMap());
  }

  Future<List<Map<String, dynamic>>> getAppointmentsForPatient(int patientId) async {
    final db = await dbHelper.db;
    final res = await db.rawQuery('''
      SELECT a.*, u.full_name as doctor_name, d.consultation_fee
      FROM $tableAppointments a
      JOIN $tableDoctors d ON a.doctor_id = d.id
      JOIN $tableUsers u ON d.user_id = u.id
      WHERE a.patient_id = ?
      ORDER BY appointment_date DESC
    ''', [patientId]);
    return res;
  }

  Future<List<Map<String, dynamic>>> getAppointmentsForDoctor(int doctorId) async {
    final db = await dbHelper.db;
    final res = await db.rawQuery('''
      SELECT a.*, u.full_name as patient_name
      FROM $tableAppointments a
      JOIN $tableUsers u ON a.patient_id = u.id
      WHERE a.doctor_id = ?
      ORDER BY appointment_date ASC
    ''', [doctorId]);
    return res;
  }

  Future<int> updateAppointment(dynamic appt) async {
    final db = await dbHelper.db;
    final map = appt is Map ? appt : appt.toMap();
    return await db.update(tableAppointments, map, where: 'id = ?', whereArgs: [map['id']]);
  }
}
