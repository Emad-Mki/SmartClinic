import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;

  factory DatabaseHelper() {
    return _instance;
  }

  DatabaseHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'smart_clinic.db');
    
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // جدول التخصصات
    await db.execute('''
      CREATE TABLE specialties (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL
      )
    ''');

    // جدول المستخدمين
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        full_name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL,
        role TEXT NOT NULL CHECK(role IN ('doctor', 'patient'))
      )
    ''');

    // جدول الأطباء
    await db.execute('''
      CREATE TABLE doctors (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        specialty_id INTEGER NOT NULL,
        consultation_fee REAL NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users(id),
        FOREIGN KEY (specialty_id) REFERENCES specialties(id)
      )
    ''');

    // جدول المواعيد
    await db.execute('''
      CREATE TABLE appointments (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        patient_id INTEGER NOT NULL,
        doctor_id INTEGER NOT NULL,
        appointment_date TEXT NOT NULL,
        appointment_time TEXT NOT NULL,
        status TEXT NOT NULL CHECK(status IN ('pending','confirmed','completed','cancelled')),
        doctor_notes TEXT,
        patient_notes TEXT,
        FOREIGN KEY (patient_id) REFERENCES users(id),
        FOREIGN KEY (doctor_id) REFERENCES doctors(id)
      )
    ''');

    // إدخال البيانات الأولية
    await _insertSeedData(db);
  }

  Future<void> _insertSeedData(Database db) async {
    // التخصصات الافتراضية
    List<Map<String, dynamic>> specialties = [
      {'name': 'أطفال'},
      {'name': 'قلبية'},
      {'name': 'أسنان'},
      {'name': 'باطنية'},
      {'name': 'عظام'},
    ];

    for (var specialty in specialties) {
      await db.insert('specialties', specialty);
    }

    // حساب طبيب تجريبي
    await db.insert('users', {
      'full_name': 'د. أحمد محمد',
      'email': 'dr@mail.com',
      'password': '654321',
      'role': 'doctor',
    }, conflictAlgorithm: ConflictAlgorithm.ignore);

    // الحصول على ID الطبيب
    List<Map<String, dynamic>> doctorUsers = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: ['dr@mail.com'],
    );

    if (doctorUsers.isNotEmpty) {
      int doctorUserId = doctorUsers.first['id'] as int;
      await db.insert('doctors', {
        'user_id': doctorUserId,
        'specialty_id': 1, // أطفال
        'consultation_fee': 100.0,
      });
    }

    // حساب مريض تجريبي
    await db.insert('users', {
      'full_name': 'مريض تجريبي',
      'email': 'pt@mail.com',
      'password': '654321',
      'role': 'patient',
    }, conflictAlgorithm: ConflictAlgorithm.ignore);
  }
}
