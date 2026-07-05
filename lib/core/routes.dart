import 'package:flutter/material.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/patient/patient_dashboard.dart';
import '../screens/patient/doctors_list.dart';
import '../screens/patient/doctor_details.dart';
import '../screens/patient/book_appointment.dart';
import '../screens/patient/my_appointments.dart';
import '../screens/doctor/doctor_dashboard.dart';
import '../screens/doctor/appointment_details.dart';
import '../screens/splash_screen.dart';

class Routes {
  static const splash = '/';
  static const login = '/login';
  static const register = '/register';
  static const patientDashboard = '/patient/dashboard';
  static const doctorsList = '/patient/doctors';
  static const doctorDetails = '/patient/doctor_details';
  static const bookAppointment = '/patient/book';
  static const myAppointments = '/patient/my_appointments';
  static const doctorDashboard = '/doctor/dashboard';
  static const appointmentDetails = '/doctor/appointment_details';

  static final routes = <String, WidgetBuilder>{
    splash: (_) => const SplashScreen(),
    login: (_) => const LoginScreen(),
    register: (_) => const RegisterScreen(),
    patientDashboard: (_) => const PatientDashboard(),
    doctorsList: (_) => const DoctorsListScreen(),
    doctorDetails: (_) => const DoctorDetailsScreen(),
    bookAppointment: (_) => const BookAppointmentScreen(),
    myAppointments: (_) => const MyAppointmentsScreen(),
    doctorDashboard: (_) => const DoctorDashboard(),
    appointmentDetails: (_) => const DoctorAppointmentDetails(),
  };
}
