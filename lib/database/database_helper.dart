import 'dart:async';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'database_schema.dart';
import 'dart:convert';
import 'package:crypto/crypto.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._internal();
  factory DatabaseHelper() => instance;
  DatabaseHelper._internal();

  Database? _db;
  Future<Database> get db async => _db ??= await initDatabase();

  Future<Database> initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'smart_clinic.db');
    _db ??= await openDatabase(path, version: 1, onCreate: _onCreate);
    return _db!;
  }

  String _hash(String p) => sha256.convert(utf8.encode(p)).toString();

  Future _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $tableSpecialties (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE $tableUsers (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        full_name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL,
        role TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE $tableDoctors (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        specialty_id INTEGER NOT NULL,
        consultation_fee REAL NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users(id),
        FOREIGN KEY (specialty_id) REFERENCES specialties(id)
      )
    ''');
    await db.execute('''
      CREATE TABLE $tableAppointments (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        patient_id INTEGER NOT NULL,
        doctor_id INTEGER NOT NULL,
        appointment_date TEXT NOT NULL,
        status TEXT NOT NULL,
        doctor_notes TEXT,
        FOREIGN KEY (patient_id) REFERENCES users(id),
        FOREIGN KEY (doctor_id) REFERENCES doctors(id)
      )
    ''');

    // seed specialties
    final specialties = ['أطفال', 'قلبية', 'أسنان', 'باطنية', 'عظام'];
    for (var s in specialties) {
      await db.insert(tableSpecialties, {'name': s});
    }

    // seed users: doctor and patient (passwords hashed)
    final drId = await db.insert(tableUsers, {
      'full_name': 'د. محمد',
      'email': 'dr@mail.com',
      'password': _hash('654321'),
      'role': 'doctor'
    });
    final ptId = await db.insert(tableUsers, {
      'full_name': 'أحمد',
      'email': 'pt@mail.com',
      'password': _hash('654321'),
      'role': 'patient'
    });

    // seed doctor entry - specialty_id = 1
    await db.insert(tableDoctors, {
      'user_id': drId,
      'specialty_id': 1,
      'consultation_fee': 50.0
    });

    // optional: seed an appointment
    await db.insert(tableAppointments, {
      'patient_id': ptId,
      'doctor_id': 1,
      'appointment_date': DateTime.now().add(const Duration(days: 2)).toIso8601String(),
      'status': 'pending',
      'doctor_notes': null,
    });
  }

  Future close() async {
    final database = _db;
    if (database != null) {
      await database.close();
    }
    _db = null;
  }
}
