import 'package:flutter/material.dart';
import '../../repositories/appointment_repository.dart';
import '../../widgets/appointment_card.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MyAppointmentsScreen extends StatefulWidget {
  const MyAppointmentsScreen({super.key});
  @override
  State<MyAppointmentsScreen> createState() => _MyAppointmentsScreenState();
}
class _MyAppointmentsScreenState extends State<MyAppointmentsScreen> {
  final repo = AppointmentRepository();
  List<Map<String, dynamic>> items = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final pid = prefs.getInt('user_id');
    if (pid == null) return;
    items = await repo.getAppointmentsForPatient(pid);
    setState(() {});
  }

  Future<void> _cancel(int id) async {
    final appt = items.firstWhere((e) => e['id'] == id);
    appt['status'] = 'cancelled';
    await repo.updateAppointment(apptFromMap(appt));
    _load();
  }

  Map<String,dynamic> apptFromMap(Map<String,dynamic> m) {
    return {
      'id': m['id'],
      'patient_id': m['patient_id'],
      'doctor_id': m['doctor_id'],
      'appointment_date': m['appointment_date'],
      'status': m['status'],
      'doctor_notes': m['doctor_notes'],
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('مواعيدي')),
      body: items.isEmpty ? const Center(child: Text('لا توجد مواعيد')) :
      ListView.builder(
        itemCount: items.length,
        itemBuilder: (ctx, i) {
          final it = items[i];
          return AppointmentCard(
            title: it['doctor_name'] ?? '—',
            subtitle: it['appointment_date'],
            status: it['status'],
            onCancel: it['status'] == 'pending' ? () => _cancel(it['id'] as int) : null,
          );
        },
      ),
    );
  }
}
