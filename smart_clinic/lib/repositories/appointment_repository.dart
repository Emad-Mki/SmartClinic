import 'package:sqflite/sqflite.dart';
import '../models/appointment.dart';
import 'database_helper.dart';

class AppointmentRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  // حجز موعد جديد
  Future<Map<String, dynamic>> bookAppointment({
    required int patientId,
    required int doctorId,
    required String appointmentDate,
    required String appointmentTime,
    String? patientNotes,
  }) async {
    try {
      final db = await _dbHelper.database;
      
      // التحقق من عدم وجود تعارض في الموعد
      List<Map<String, dynamic>> existing = await db.query(
        'appointments',
        where: 'doctor_id = ? AND appointment_date = ? AND appointment_time = ? AND status != ?',
        whereArgs: [doctorId, appointmentDate, appointmentTime, 'cancelled'],
      );

      if (existing.isNotEmpty) {
        return {'success': false, 'message': 'هذا الموعد محجوز مسبقاً'};
      }

      int id = await db.insert('appointments', {
        'patient_id': patientId,
        'doctor_id': doctorId,
        'appointment_date': appointmentDate,
        'appointment_time': appointmentTime,
        'status': 'pending',
        'patient_notes': patientNotes,
      });

      return {'success': true, 'appointmentId': id, 'message': 'تم حجز الموعد بنجاح'};
    } catch (e) {
      return {'success': false, 'message': 'حدث خطأ: ${e.toString()}'};
    }
  }

  // الحصول على مواعيد المريض
  Future<List<Appointment>> getPatientAppointments(int patientId, {String? status}) async {
    try {
      final db = await _dbHelper.database;
      
      String query = '''
        SELECT a.*, u.full_name as doctor_name, s.name as specialty_name
        FROM appointments a
        JOIN doctors d ON a.doctor_id = d.id
        JOIN users u ON d.user_id = u.id
        JOIN specialties s ON d.specialty_id = s.id
        WHERE a.patient_id = ?
      ''';

      List<dynamic> whereArgs = [patientId];

      if (status != null) {
        query += ' AND a.status = ?';
        whereArgs.add(status);
      }

      query += ' ORDER BY a.appointment_date DESC, a.appointment_time DESC';

      List<Map<String, dynamic>> maps = await db.rawQuery(query, whereArgs);
      return List.generate(maps.length, (i) => Appointment.fromMap(maps[i]));
    } catch (e) {
      return [];
    }
  }

  // الحصول على مواعيد الطبيب
  Future<List<Appointment>> getDoctorAppointments(int doctorId, {String? status}) async {
    try {
      final db = await _dbHelper.database;
      
      String query = '''
        SELECT a.*, u.full_name as patient_name
        FROM appointments a
        JOIN users u ON a.patient_id = u.id
        WHERE a.doctor_id = ?
      ''';

      List<dynamic> whereArgs = [doctorId];

      if (status != null) {
        query += ' AND a.status = ?';
        whereArgs.add(status);
      }

      query += ' ORDER BY a.appointment_date ASC, a.appointment_time ASC';

      List<Map<String, dynamic>> maps = await db.rawQuery(query, whereArgs);
      return List.generate(maps.length, (i) => Appointment.fromMap(maps[i]));
    } catch (e) {
      return [];
    }
  }

  // تحديث حالة الموعد
  Future<Map<String, dynamic>> updateAppointmentStatus(
    int appointmentId, 
    String status, 
    {String? doctorNotes}
  ) async {
    try {
      final db = await _dbHelper.database;
      
      Map<String, dynamic> data = {'status': status};
      if (doctorNotes != null) {
        data['doctor_notes'] = doctorNotes;
      }

      await db.update(
        'appointments',
        data,
        where: 'id = ?',
        whereArgs: [appointmentId],
      );

      return {'success': true, 'message': 'تم تحديث الموعد بنجاح'};
    } catch (e) {
      return {'success': false, 'message': 'حدث خطأ: ${e.toString()}'};
    }
  }

  // إلغاء موعد
  Future<Map<String, dynamic>> cancelAppointment(int appointmentId) async {
    return updateAppointmentStatus(appointmentId, 'cancelled');
  }

  // الحصول على تفاصيل موعد محدد
  Future<Appointment?> getAppointmentById(int appointmentId) async {
    try {
      final db = await _dbHelper.database;
      
      String query = '''
        SELECT a.*, 
          pu.full_name as patient_name,
          du.full_name as doctor_name,
          s.name as specialty_name
        FROM appointments a
        JOIN users pu ON a.patient_id = pu.id
        JOIN doctors d ON a.doctor_id = d.id
        JOIN users du ON d.user_id = du.id
        JOIN specialties s ON d.specialty_id = s.id
        WHERE a.id = ?
      ''';

      List<Map<String, dynamic>> maps = await db.rawQuery(query, [appointmentId]);
      
      if (maps.isEmpty) return null;
      return Appointment.fromMap(maps.first);
    } catch (e) {
      return null;
    }
  }

  // الحصول على عدد المواعيد حسب الحالة
  Future<Map<String, int>> getAppointmentStats(int userId, bool isDoctor) async {
    try {
      final db = await _dbHelper.database;
      
      String column = isDoctor ? 'doctor_id' : 'patient_id';
      
      List<Map<String, dynamic>> result = await db.rawQuery('''
        SELECT 
          SUM(CASE WHEN status = 'pending' THEN 1 ELSE 0 END) as pending,
          SUM(CASE WHEN status = 'confirmed' THEN 1 ELSE 0 END) as confirmed,
          SUM(CASE WHEN status = 'completed' THEN 1 ELSE 0 END) as completed,
          SUM(CASE WHEN status = 'cancelled' THEN 1 ELSE 0 END) as cancelled
        FROM appointments
        WHERE $column = ?
      ''', [userId]);

      if (result.isEmpty) {
        return {'pending': 0, 'confirmed': 0, 'completed': 0, 'cancelled': 0};
      }

      return {
        'pending': (result.first['pending'] ?? 0) as int,
        'confirmed': (result.first['confirmed'] ?? 0) as int,
        'completed': (result.first['completed'] ?? 0) as int,
        'cancelled': (result.first['cancelled'] ?? 0) as int,
      };
    } catch (e) {
      return {'pending': 0, 'confirmed': 0, 'completed': 0, 'cancelled': 0};
    }
  }
}
