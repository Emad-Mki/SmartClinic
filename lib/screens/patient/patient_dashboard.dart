import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/routes.dart';
import '../../providers/auth_provider.dart';
import 'package:provider/provider.dart';

class PatientDashboard extends StatefulWidget {
  const PatientDashboard({super.key});
  @override
  State<PatientDashboard> createState() => _PatientDashboardState();
}
class _PatientDashboardState extends State<PatientDashboard> {
  String name = '';
  @override
  void initState() {
    super.initState();
    _loadName();
  }
  Future<void> _loadName() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() => name = prefs.getString('user_name') ?? '');
  }
  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    return Scaffold(
      appBar: AppBar(title: const Text('لوحة المريض')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          Align(alignment: Alignment.centerLeft, child: Text('مرحبا، $name', style: const TextStyle(fontSize: 20))),
          const SizedBox(height: 16),
          Wrap(spacing: 12, runSpacing: 12, children: [
            _card('الأطباء', Icons.local_hospital, () => Navigator.pushNamed(context, Routes.doctorsList)),
            _card('مواعيدي', Icons.calendar_month, () => Navigator.pushNamed(context, Routes.myAppointments)),
            _card('حجز جديد', Icons.add, () => Navigator.pushNamed(context, Routes.doctorsList)),
            _card('الحساب', Icons.person, () => _logout(auth)),
          ]),
        ]),
      ),
    );
  }
  Widget _card(String title, IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        child: SizedBox(width: 150, height: 100, child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(icon, size: 36, color: Theme.of(context).primaryColor),
          const SizedBox(height: 8),
          Text(title)
        ])),
      ),
    );
  }

  Future<void> _logout(AuthProvider auth) async {
    await auth.logout();
    Navigator.pushReplacementNamed(context, Routes.login);
  }
}
