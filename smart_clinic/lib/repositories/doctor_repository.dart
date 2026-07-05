import 'package:sqflite/sqflite.dart';
import '../models/doctor.dart';
import '../models/specialty.dart';
import 'database_helper.dart';

class DoctorRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  // الحصول على جميع التخصصات
  Future<List<Specialty>> getAllSpecialties() async {
    try {
      final db = await _dbHelper.database;
      List<Map<String, dynamic>> maps = await db.query('specialties');
      return List.generate(maps.length, (i) => Specialty.fromMap(maps[i]));
    } catch (e) {
      return [];
    }
  }

  // الحصول على جميع الأطباء مع معلومات التخصص واسم الطبيب
  Future<List<Doctor>> getAllDoctors({int? specialtyId}) async {
    try {
      final db = await _dbHelper.database;
      
      String query = '''
        SELECT d.*, u.full_name as doctor_name, s.name as specialty_name
        FROM doctors d
        JOIN users u ON d.user_id = u.id
        JOIN specialties s ON d.specialty_id = s.id
      ''';
      
      if (specialtyId != null) {
        query += ' WHERE d.specialty_id = $specialtyId';
      }

      List<Map<String, dynamic>> maps = await db.rawQuery(query);
      return List.generate(maps.length, (i) => Doctor.fromMap(maps[i]));
    } catch (e) {
      return [];
    }
  }

  // البحث عن أطباء بالاسم
  Future<List<Doctor>> searchDoctorsByName(String name) async {
    try {
      final db = await _dbHelper.database;
      
      String query = '''
        SELECT d.*, u.full_name as doctor_name, s.name as specialty_name
        FROM doctors d
        JOIN users u ON d.user_id = u.id
        JOIN specialties s ON d.specialty_id = s.id
        WHERE u.full_name LIKE ?
      ''';

      List<Map<String, dynamic>> maps = await db.rawQuery(
        query, 
        ['%$name%']
      );
      return List.generate(maps.length, (i) => Doctor.fromMap(maps[i]));
    } catch (e) {
      return [];
    }
  }

  // الحصول على طبيب حسب ID
  Future<Doctor?> getDoctorById(int doctorId) async {
    try {
      final db = await _dbHelper.database;
      
      String query = '''
        SELECT d.*, u.full_name as doctor_name, s.name as specialty_name
        FROM doctors d
        JOIN users u ON d.user_id = u.id
        JOIN specialties s ON d.specialty_id = s.id
        WHERE d.id = ?
      ''';

      List<Map<String, dynamic>> maps = await db.rawQuery(query, [doctorId]);
      
      if (maps.isEmpty) return null;
      return Doctor.fromMap(maps.first);
    } catch (e) {
      return null;
    }
  }

  // الحصول على معلومات مستخدم الطبيب
  Future<Map<String, dynamic>?> getDoctorUserInfo(int userId) async {
    try {
      final db = await _dbHelper.database;
      
      String query = '''
        SELECT u.*, d.id as doctor_id, d.specialty_id, d.consultation_fee, s.name as specialty_name
        FROM users u
        JOIN doctors d ON u.id = d.user_id
        JOIN specialties s ON d.specialty_id = s.id
        WHERE u.id = ? AND u.role = 'doctor'
      ''';

      List<Map<String, dynamic>> maps = await db.rawQuery(query, [userId]);
      
      if (maps.isEmpty) return null;
      return maps.first;
    } catch (e) {
      return null;
    }
  }
}
