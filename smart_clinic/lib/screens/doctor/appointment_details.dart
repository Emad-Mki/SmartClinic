import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/constants.dart';
import '../models/appointment.dart';
import '../repositories/appointment_repository.dart';

class AppointmentDetailsScreen extends StatefulWidget {
  const AppointmentDetailsScreen({Key? key}) : super(key: key);

  @override
  State<AppointmentDetailsScreen> createState() => _AppointmentDetailsScreenState();
}

class _AppointmentDetailsScreenState extends State<AppointmentDetailsScreen> {
  final AppointmentRepository _appointmentRepository = AppointmentRepository();
  Appointment? _appointment;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAppointmentDetails();
  }

  Future<void> _loadAppointmentDetails() async {
    final appointmentId = ModalRoute.of(context)!.settings.arguments as int?;
    if (appointmentId != null) {
      final appointment = await _appointmentRepository.getAppointmentById(appointmentId);
      setState(() {
        _appointment = appointment;
        _isLoading = false;
      });
    }
  }

  Future<void> _updateStatus(String status) async {
    String? notes;
    
    if (status == 'completed') {
      notes = await _showNotesDialog();
      if (notes == null) return;
    }

    final result = await _appointmentRepository.updateAppointmentStatus(
      _appointment!.id!,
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
      _loadAppointmentDetails();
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
    final notesController = TextEditingController(text: _appointment?.doctorNotes ?? '');
    
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('الملاحظات الطبية'),
        content: TextField(
          controller: notesController,
          maxLines: 5,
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
    return Scaffold(
      appBar: AppBar(
        title: const Text('تفاصيل الموعد'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _appointment == null
              ? const Center(child: Text('الموعد غير موجود'))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // حالة الموعد
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: _getStatusColor(_appointment!.status).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: _getStatusColor(_appointment!.status)),
                        ),
                        child: Column(
                          children: [
                            Icon(
                              _getStatusIcon(_appointment!.status),
                              size: 48,
                              color: _getStatusColor(_appointment!.status),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _getStatusText(_appointment!.status),
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: _getStatusColor(_appointment!.status),
                                fontFamily: 'Cairo',
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      // معلومات المريض
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'معلومات المريض',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  fontFamily: 'Cairo',
                                ),
                              ),
                              const Divider(),
                              _buildInfoRow(Icons.person, 'اسم المريض', _appointment!.patientName ?? '-'),
                              const SizedBox(height: 8),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // تفاصيل الموعد
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'تفاصيل الموعد',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  fontFamily: 'Cairo',
                                ),
                              ),
                              const Divider(),
                              _buildInfoRow(Icons.calendar_today, 'التاريخ', _appointment!.appointmentDate),
                              const SizedBox(height: 8),
                              _buildInfoRow(Icons.access_time, 'الوقت', _appointment!.appointmentTime.isNotEmpty ? _appointment!.appointmentTime : '-'),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // ملاحظات الطبيب
                      if (_appointment!.doctorNotes != null && _appointment!.doctorNotes!.isNotEmpty)
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'الملاحظات الطبية',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    fontFamily: 'Cairo',
                                  ),
                                ),
                                const Divider(),
                                Text(
                                  _appointment!.doctorNotes!,
                                  style: const TextStyle(fontFamily: 'Cairo'),
                                ),
                              ],
                            ),
                          ),
                        ),
                      const SizedBox(height: 24),

                      // أزرار الإجراءات
                      if (_appointment!.status == 'pending') ...[
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () => _updateStatus('confirmed'),
                                icon: const Icon(Icons.check),
                                label: const Text('قبول'),
                                style: ElevatedButton.styleFrom(backgroundColor: AppColors.accent),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () => _updateStatus('cancelled'),
                                icon: const Icon(Icons.close),
                                label: const Text('رفض'),
                                style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
                              ),
                            ),
                          ],
                        ),
                      ] else if (_appointment!.status == 'confirmed') ...[
                        ElevatedButton.icon(
                          onPressed: () => _updateStatus('completed'),
                          icon: const Icon(Icons.done_all),
                          label: const Text('إنهاء الموعد'),
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(double.infinity, 50),
                            backgroundColor: AppColors.accent,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, color: AppColors.primary, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(color: AppColors.textSecondary, fontSize: 12, fontFamily: 'Cairo'),
              ),
              Text(
                value,
                style: const TextStyle(fontWeight: FontWeight.bold, fontFamily: 'Cairo'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'pending':
        return AppColors.warning;
      case 'confirmed':
        return AppColors.primary;
      case 'completed':
        return AppColors.accent;
      case 'cancelled':
        return AppColors.error;
      default:
        return AppColors.secondary;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'pending':
        return Icons.schedule;
      case 'confirmed':
        return Icons.check_circle;
      case 'completed':
        return Icons.done_all;
      case 'cancelled':
        return Icons.cancel;
      default:
        return Icons.help;
    }
  }

  String _getStatusText(String status) {
    switch (status) {
      case 'pending':
        return 'قيد الانتظار';
      case 'confirmed':
        return 'مؤكد';
      case 'completed':
        return 'مكتمل';
      case 'cancelled':
        return 'ملغي';
      default:
        return status;
    }
  }
}
