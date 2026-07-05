import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/routes.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}
class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkLogin();
  }
  Future<void> _checkLogin() async {
    final prefs = await SharedPreferences.getInstance();
    final role = prefs.getString('role');
    await Future.delayed(const Duration(milliseconds: 800));
    if (role == 'doctor') {
      Navigator.pushReplacementNamed(context, Routes.doctorDashboard);
    } else if (role == 'patient') {
      Navigator.pushReplacementNamed(context, Routes.patientDashboard);
    } else {
      Navigator.pushReplacementNamed(context, Routes.login);
    }
  }
  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}
