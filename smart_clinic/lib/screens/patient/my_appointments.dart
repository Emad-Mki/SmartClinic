import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/constants.dart';
import '../models/appointment.dart';
import '../providers/auth_provider.dart';
import '../repositories/appointment_repository.dart';
import '../widgets/appointment_card.dart';

class MyAppointmentsScreen extends StatefulWidget {
  const MyAppointmentsScreen({Key? key}) : super(key: key);

  @override
  State<MyAppointmentsScreen> createState() => _MyAppointmentsScreenState();
}

class _MyAppointmentsScreenState extends State<MyAppointmentsScreen> with SingleTickerProviderStateMixin {
  final AppointmentRepository _appointmentRepository = AppointmentRepository();
  late TabController _tabController;
  
  List<Appointment> _upcomingAppointments = [];
  List<Appointment> _pastAppointments = [];
  List<Appointment> _cancelledAppointments = [];
  
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadAppointments();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadAppointments() async {
    setState(() {
      _isLoading = true;
    });

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    if (authProvider.currentUser == null) return;

    final patientId = authProvider.currentUser!.id!;

    // تحميل المواعيد القادمة والمكتملة
    final allAppointments = await _appointmentRepository.getPatientAppointments(patientId);
    
    final now = DateTime.now();
    
    setState(() {
      _upcomingAppointments = allAppointments.where((a) {
        final apptDate = DateTime.parse('${a.appointmentDate} ${a.appointmentTime.isNotEmpty ? a.appointmentTime : "00:00"}');
        return apptDate.isAfter(now) && a.status != 'cancelled';
      }).toList();

      _pastAppointments = allAppointments.where((a) {
        final apptDate = DateTime.parse('${a.appointmentDate} ${a.appointmentTime.isNotEmpty ? a.appointmentTime : "00:00"}');
        return apptDate.isBefore(now) || a.status == 'completed';
      }).toList();

      _cancelledAppointments = allAppointments.where((a) => a.status == 'cancelled').toList();
      
      _isLoading = false;
    });
  }

  Future<void> _cancelAppointment(int appointmentId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تأكيد الإلغاء'),
        content: const Text('هل أنت متأكد من إلغاء هذا الموعد؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('تأكيد'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final result = await _appointmentRepository.cancelAppointment(appointmentId);
      if (result['success'] == true && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message']),
            backgroundColor: AppColors.accent,
          ),
        );
        _loadAppointments();
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message']),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('مواعيدي'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'القادمة'),
            Tab(text: 'السابقة'),
            Tab(text: 'الملغية'),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                _buildAppointmentList(_upcomingAppointments, true),
                _buildAppointmentList(_pastAppointments, false),
                _buildAppointmentList(_cancelledAppointments, false),
              ],
            ),
    );
  }

  Widget _buildAppointmentList(List<Appointment> appointments, bool isUpcoming) {
    if (appointments.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.event_busy, size: 64, color: AppColors.textSecondary),
            const SizedBox(height: 16),
            Text(
              isUpcoming ? 'لا توجد مواعيد قادمة' : 'لا توجد مواعيد',
              style: const TextStyle(fontSize: 16, fontFamily: 'Cairo'),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.only(top: 8, bottom: 80),
      itemCount: appointments.length,
      itemBuilder: (context, index) {
        final appointment = appointments[index];
        return AppointmentCard(
          appointment: appointment,
          onTap: () {
            // يمكن التنقل لتفاصيل الموعد
          },
          onAction: isUpcoming && appointment.status == 'pending'
              ? () => _cancelAppointment(appointment.id!)
              : null,
          actionButtonText: isUpcoming && appointment.status == 'pending' ? 'إلغاء الموعد' : null,
        );
      },
    );
  }
}
