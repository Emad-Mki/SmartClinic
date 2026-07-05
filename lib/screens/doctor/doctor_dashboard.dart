import 'package:flutter/material.dart';
import '../../repositories/appointment_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'appointment_details.dart';

class DoctorDashboard extends StatefulWidget {
  const DoctorDashboard({super.key});
  @override
  State<DoctorDashboard> createState() => _DoctorDashboardState();
}
class _DoctorDashboardState extends State<DoctorDashboard> {
  final repo = AppointmentRepository();
  List<Map<String, dynamic>> items = [];
  int? doctorId;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    // find doctor ID in doctors table by user_id
    final prefs = await SharedPreferences.getInstance();
    final uid = prefs.getInt('user_id');
    if (uid == null) return;
    final db = await repo.dbHelper.db;
    final res = await db.query('doctors', where: 'user_id = ?', whereArgs: [uid]);
    if (res.isNotEmpty) {
      doctorId = res.first['id'] as int;
      items = await repo.getAppointmentsForDoctor(doctorId!);
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('لوحة الطبيب')),
      body: items.isEmpty ? const Center(child: Text('لا توجد مواعيد')) : ListView.builder(
        itemCount: items.length,
        itemBuilder: (ctx, i) {
          final a = items[i];
          return ListTile(
            title: Text(a['patient_name'] ?? ''),
            subtitle: Text(a['appointment_date'] ?? ''),
            trailing: Text(a['status'] ?? ''),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DoctorAppointmentDetails(appointment: a))),
          );
        },
      ),
    );
  }
}
