import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/constants.dart';
import '../core/routes.dart';
import '../providers/auth_provider.dart';
import '../repositories/appointment_repository.dart';

class PatientDashboard extends StatefulWidget {
  const PatientDashboard({Key? key}) : super(key: key);

  @override
  State<PatientDashboard> createState() => _PatientDashboardState();
}

class _PatientDashboardState extends State<PatientDashboard> {
  final AppointmentRepository _appointmentRepository = AppointmentRepository();
  Map<String, int> _stats = {'pending': 0, 'confirmed': 0, 'completed': 0, 'cancelled': 0};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    if (authProvider.currentUser != null) {
      final stats = await _appointmentRepository.getAppointmentStats(
        authProvider.currentUser!.id!,
        false,
      );
      setState(() {
        _stats = stats;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final userName = authProvider.currentUser?.fullName ?? 'مريض';

    return Scaffold(
      appBar: AppBar(
        title: const Text('لوحة التحكم'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () {
              Navigator.pushNamed(context, AppRoutes.profile);
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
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
                            'مرحباً، $userName',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Cairo',
                            ),
                          ),
                          const Text(
                            'أهلاً بك في العيادة الذكية',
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
              'إحصائيات مواعيدي',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, fontFamily: 'Cairo'),
            ),
            const SizedBox(height: 12),
            if (_isLoading)
              const Center(child: CircularProgressIndicator())
            else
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

            // بطاقات سريعة
            const Text(
              'خدمات سريعة',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, fontFamily: 'Cairo'),
            ),
            const SizedBox(height: 12),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.5,
              children: [
                _buildQuickActionCard(
                  'الأطباء',
                  Icons.medical_services,
                  AppColors.primary,
                  () {
                    Navigator.pushNamed(context, AppRoutes.doctorsList);
                  },
                ),
                _buildQuickActionCard(
                  'مواعيدي',
                  Icons.calendar_today,
                  AppColors.accent,
                  () {
                    Navigator.pushNamed(context, AppRoutes.myAppointments);
                  },
                ),
                _buildQuickActionCard(
                  'حجز جديد',
                  Icons.add_circle,
                  AppColors.warning,
                  () {
                    Navigator.pushNamed(context, AppRoutes.doctorsList);
                  },
                ),
                _buildQuickActionCard(
                  'الحساب',
                  Icons.person,
                  AppColors.secondary,
                  () {
                    Navigator.pushNamed(context, AppRoutes.profile);
                  },
                ),
              ],
            ),
          ],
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

  Widget _buildQuickActionCard(String label, IconData icon, Color color, VoidCallback onTap) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 32, color: color),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(fontFamily: 'Cairo'),
            ),
          ],
        ),
      ),
    );
  }
}
