import 'package:sqflite/sqflite.dart';
import '../models/user.dart';
import 'database_helper.dart';

class AuthRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  // تسجيل مستخدم جديد
  Future<Map<String, dynamic>> register({
    required String fullName,
    required String email,
    required String password,
    required String role,
    int? specialtyId,
    double? consultationFee,
  }) async {
    try {
      final db = await _dbHelper.database;
      
      // التحقق من عدم تكرار البريد
      List<Map<String, dynamic>> existingUsers = await db.query(
        'users',
        where: 'email = ?',
        whereArgs: [email],
      );

      if (existingUsers.isNotEmpty) {
        return {'success': false, 'message': 'البريد الإلكتروني مسجل مسبقاً'};
      }

      // إدخال المستخدم
      int userId = await db.insert('users', {
        'full_name': fullName,
        'email': email,
        'password': password,
        'role': role,
      });

      // إذا كان طبيباً، نضيف بيانات إضافية
      if (role == 'doctor' && specialtyId != null && consultationFee != null) {
        await db.insert('doctors', {
          'user_id': userId,
          'specialty_id': specialtyId,
          'consultation_fee': consultationFee,
        });
      }

      return {'success': true, 'userId': userId, 'message': 'تم التسجيل بنجاح'};
    } catch (e) {
      return {'success': false, 'message': 'حدث خطأ: ${e.toString()}'};
    }
  }

  // تسجيل الدخول
  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final db = await _dbHelper.database;
      
      List<Map<String, dynamic>> users = await db.query(
        'users',
        where: 'email = ? AND password = ?',
        whereArgs: [email, password],
      );

      if (users.isEmpty) {
        return {'success': false, 'message': 'البريد أو كلمة المرور غير صحيحة'};
      }

      User user = User.fromMap(users.first);
      return {
        'success': true,
        'user': user,
        'message': 'تم تسجيل الدخول بنجاح',
      };
    } catch (e) {
      return {'success': false, 'message': 'حدث خطأ: ${e.toString()}'};
    }
  }

  // الحصول على مستخدم حسب ID
  Future<User?> getUserById(int userId) async {
    try {
      final db = await _dbHelper.database;
      
      List<Map<String, dynamic>> users = await db.query(
        'users',
        where: 'id = ?',
        whereArgs: [userId],
      );

      if (users.isEmpty) return null;
      return User.fromMap(users.first);
    } catch (e) {
      return null;
    }
  }
}
