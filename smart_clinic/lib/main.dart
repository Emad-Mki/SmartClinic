import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/constants.dart';
import 'core/routes.dart';
import 'database/database_helper.dart';
import 'providers/auth_provider.dart';
import 'providers/data_provider.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/patient/patient_dashboard.dart';
import 'screens/patient/doctors_list.dart';
import 'screens/patient/doctor_details.dart';
import 'screens/patient/book_appointment.dart';
import 'screens/patient/my_appointments.dart';
import 'screens/patient/profile_screen.dart';
import 'screens/doctor/doctor_dashboard.dart';
import 'screens/doctor/appointment_details.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // تهيئة قاعدة البيانات
  final dbHelper = DatabaseHelper();
  await dbHelper.database;
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => DataProvider()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: AppConstants.appName,
        theme: AppTheme.lightTheme,
        initialRoute: AppRoutes.login,
        routes: {
          AppRoutes.login: (context) => const LoginScreen(),
          AppRoutes.register: (context) => const RegisterScreen(),
          AppRoutes.patientDashboard: (context) => const PatientDashboard(),
          AppRoutes.doctorsList: (context) => const DoctorsListScreen(),
          AppRoutes.doctorDetails: (context) => const DoctorDetailsScreen(),
          AppRoutes.bookAppointment: (context) => const BookAppointmentScreen(),
          AppRoutes.myAppointments: (context) => const MyAppointmentsScreen(),
          AppRoutes.doctorDashboard: (context) => const DoctorDashboard(),
          AppRoutes.appointmentDetails: (context) => const AppointmentDetailsScreen(),
          AppRoutes.profile: (context) => const ProfileScreen(),
        },
      ),
    );
  }
}
