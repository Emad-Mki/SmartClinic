import 'package:sqflite/sqflite.dart';
import '../database/database_helper.dart';
import '../database/database_schema.dart';
import '../models/doctor.dart';
import '../models/specialty.dart';

class DoctorRepository {
  final dbHelper = DatabaseHelper.instance;

  Future<List<Map<String, dynamic>>> fetchAllDoctors({String? nameQuery, int? specialtyId}) async {
    final db = await dbHelper.db;
    String sql = '''
      SELECT d.id as doctor_id, u.id as user_id, u.full_name, u.email, s.name as specialty, d.consultation_fee
      FROM $tableDoctors d
      JOIN $tableUsers u ON d.user_id = u.id
      JOIN $tableSpecialties s ON d.specialty_id = s.id
    ''';
    List<String> where = [];
    List<dynamic> args = [];
    if (nameQuery != null && nameQuery.isNotEmpty) {
      where.add('u.full_name LIKE ?');
      args.add('%$nameQuery%');
    }
    if (specialtyId != null) {
      where.add('d.specialty_id = ?');
      args.add(specialtyId);
    }
    if (where.isNotEmpty) {
      sql += ' WHERE ' + where.join(' AND ');
    }
    final res = await db.rawQuery(sql, args);
    return res;
  }

  Future<List<Map<String, dynamic>>> fetchSpecialties() async {
    final db = await dbHelper.db;
    return await db.query(tableSpecialties);
  }

  Future<Map<String, dynamic>?> getDoctorById(int doctorId) async {
    final db = await dbHelper.db;
    final res = await db.rawQuery('''
      SELECT d.id as doctor_id, u.id as user_id, u.full_name, u.email, s.name as specialty, d.consultation_fee
      FROM $tableDoctors d
      JOIN $tableUsers u ON d.user_id = u.id
      JOIN $tableSpecialties s ON d.specialty_id = s.id
      WHERE d.id = ?
    ''', [doctorId]);
    if (res.isNotEmpty) return res.first;
    return null;
  }
}
