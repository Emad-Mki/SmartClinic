import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/constants.dart';
import '../core/routes.dart';
import '../providers/auth_provider.dart';
import '../repositories/appointment_repository.dart';
import '../widgets/appointment_card.dart';

class DoctorDashboard extends StatefulWidget {
  const DoctorDashboard({Key? key}) : super(key: key);

  @override
  State<DoctorDashboard> createState() => _DoctorDashboardState();
}

class _DoctorDashboardState extends State<DoctorDashboard> with SingleTickerProviderStateMixin {
  final AppointmentRepository _appointmentRepository = AppointmentRepository();
  
  Map<String, int> _stats = {'pending': 0, 'confirmed': 0, 'completed': 0, 'cancelled': 0};
  List<Appointment> _todayAppointments = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    setState(() {
      _isLoading = true;
    });

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    if (authProvider.currentUser == null) return;

    final doctorId = authProvider.currentUser!.id!;

    // تحميل الإحصائيات
    final stats = await _appointmentRepository.getAppointmentStats(doctorId, true);
    
    // تحميل مواعيد اليوم
    final today = DateTime.now();
    final todayStr = '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
    final allAppointments = await _appointmentRepository.getDoctorAppointments(doctorId);
    
    final todayAppts = allAppointments.where((a) => a.appointmentDate == todayStr).toList();

    setState(() {
      _stats = stats;
      _todayAppointments = todayAppts;
      _isLoading = false;
    });
  }

  Future<void> _updateAppointmentStatus(int appointmentId, String status) async {
    String? notes;
    
    if (status == 'completed') {
      notes = await _showNotesDialog();
      if (notes == null) return; // المستخدم ألغى
    }

    final result = await _appointmentRepository.updateAppointmentStatus(
      appointmentId,
      status,
      doctorNotes: notes,
    );

    if (result['success'] == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message']),
          backgroundColor: AppColors.accent,
        ),
      );
      _loadDashboardData();
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message']),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  Future<String?> _showNotesDialog() async {
    final notesController = TextEditingController();
    
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('إضافة ملاحظات طبية'),
        content: TextField(
          controller: notesController,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: 'اكتب الملاحظات أو الوصفة هنا...',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, null),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, notesController.text),
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final doctorName = authProvider.currentUser?.fullName ?? 'طبيب';

    return Scaffold(
      appBar: AppBar(
        title: const Text('لوحة تحكم الطبيب'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () {
              Navigator.pushNamed(context, AppRoutes.profile);
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadDashboardData,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ترحيب
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 30,
                              backgroundColor: AppColors.primary,
                              child: const Icon(Icons.person, size: 30, color: Colors.white),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'د. $doctorName',
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      fontFamily: 'Cairo',
                                    ),
                                  ),
                                  const Text(
                                    'أهلاً بك في لوحة التحكم',
                                    style: TextStyle(color: AppColors.textSecondary, fontFamily: 'Cairo'),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // إحصائيات
                    const Text(
                      'إحصائيات المواعيد',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, fontFamily: 'Cairo'),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        _buildStatCard('قيد الانتظار', _stats['pending'] ?? 0, AppColors.warning),
                        const SizedBox(width: 12),
                        _buildStatCard('مؤكدة', _stats['confirmed'] ?? 0, AppColors.primary),
                        const SizedBox(width: 12),
                        _buildStatCard('مكتملة', _stats['completed'] ?? 0, AppColors.accent),
                        const SizedBox(width: 12),
                        _buildStatCard('ملغية', _stats['cancelled'] ?? 0, AppColors.error),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // مواعيد اليوم
                    const Text(
                      'مواعيد اليوم',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, fontFamily: 'Cairo'),
                    ),
                    const SizedBox(height: 12),
                    if (_todayAppointments.isEmpty)
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(32),
                          child: Center(
                            child: Column(
                              children: [
                                Icon(Icons.event_busy, size: 48, color: AppColors.textSecondary),
                                const SizedBox(height: 8),
                                const Text(
                                  'لا توجد مواعيد اليوم',
                                  style: TextStyle(fontFamily: 'Cairo'),
                                ),
                              ],
                            ),
                          ),
                        ),
                      )
                    else
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _todayAppointments.length,
                        itemBuilder: (context, index) {
                          final appointment = _todayAppointments[index];
                          return AppointmentCard(
                            appointment: appointment,
                            isDoctorView: true,
                            onTap: () {
                              Navigator.pushNamed(
                                context,
                                AppRoutes.appointmentDetails,
                                arguments: appointment.id,
                              ).then((_) => _loadDashboardData());
                            },
                            onAction: appointment.status == 'pending'
                                ? () => _updateAppointmentStatus(appointment.id!, 'confirmed')
                                : null,
                            actionButtonText: appointment.status == 'pending' ? 'قبول الموعد' : null,
                          );
                        },
                      ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildStatCard(String label, int count, Color color) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Text(
                '$count',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: color,
                  fontFamily: 'Cairo',
                ),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: const TextStyle(fontSize: 12, fontFamily: 'Cairo'),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
