import 'package:sqflite/sqflite.dart';
import '../database/database_helper.dart';
import '../database/database_schema.dart';
import '../models/user.dart';
import 'dart:convert';
import 'package:crypto/crypto.dart';

class AuthRepository {
  final dbHelper = DatabaseHelper.instance;

  String _hash(String p) => sha256.convert(utf8.encode(p)).toString();

  Future<UserModel?> login(String email, String password) async {
    final db = await dbHelper.db;
    final hashed = _hash(password);
    final res = await db.query(tableUsers,
        where: 'email = ? AND password = ?', whereArgs: [email, hashed]);
    if (res.isNotEmpty) {
      return UserModel.fromMap(res.first);
    }
    return null;
  }

  Future<UserModel?> getUserById(int id) async {
    final db = await dbHelper.db;
    final res = await db.query(tableUsers, where: 'id = ?', whereArgs: [id]);
    if (res.isNotEmpty) return UserModel.fromMap(res.first);
    return null;
  }

  Future<int> register(UserModel user, {double? doctorFee, int? specialtyId}) async {
    final db = await dbHelper.db;
    final hashed = _hash(user.password);
    final userMap = {
      'full_name': user.fullName,
      'email': user.email,
      'password': hashed,
      'role': user.role,
    };
    final id = await db.insert(tableUsers, userMap);
    if (user.role == 'doctor' && specialtyId != null && doctorFee != null) {
      await db.insert(tableDoctors, {
        'user_id': id,
        'specialty_id': specialtyId,
        'consultation_fee': doctorFee,
      });
    }
    return id;
  }

  Future<bool> emailExists(String email) async {
    final db = await dbHelper.db;
    final res = await db.query(tableUsers, where: 'email = ?', whereArgs: [email]);
    return res.isNotEmpty;
  }
}
