import 'package:flutter/material.dart';
import '../../repositories/appointment_repository.dart';

class DoctorAppointmentDetails extends StatefulWidget {
  final Map<String, dynamic>? appointment;
  const DoctorAppointmentDetails({super.key, this.appointment});
  @override
  State<DoctorAppointmentDetails> createState() => _DoctorAppointmentDetailsState();
}
class _DoctorAppointmentDetailsState extends State<DoctorAppointmentDetails> {
  final repo = AppointmentRepository();
  String status = '';
  final _notes = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.appointment != null) {
      status = widget.appointment!['status'] ?? '';
      _notes.text = widget.appointment!['doctor_notes'] ?? '';
    }
  }

  Future<void> _save() async {
    final m = {
      'id': widget.appointment!['id'],
      'patient_id': widget.appointment!['patient_id'],
      'doctor_id': widget.appointment!['doctor_id'],
      'appointment_date': widget.appointment!['appointment_date'],
      'status': status,
      'doctor_notes': _notes.text,
    };
    await repo.updateAppointment(m);
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم التحديث')));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.appointment == null) return const Scaffold(body: Center(child: Text('لا توجد بيانات')));
    return Scaffold(
      appBar: AppBar(title: const Text('تفاصيل الموعد')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          Text('المريض: ${widget.appointment!['patient_name']}'),
          const SizedBox(height: 8),
          Text('الوقت: ${widget.appointment!['appointment_date']}'),
          const SizedBox(height: 8),
          DropdownButton<String>(
            value: status,
            items: const [
              DropdownMenuItem(value: 'pending', child: Text('معلق')),
              DropdownMenuItem(value: 'confirmed', child: Text('مؤكد')),
              DropdownMenuItem(value: 'completed', child: Text('مكتمل')),
              DropdownMenuItem(value: 'cancelled', child: Text('ملغى')),
            ],
            onChanged: (v){ if (v!=null) setState(()=>status=v); },
          ),
          const SizedBox(height: 8),
          TextField(controller: _notes, decoration: const InputDecoration(labelText: 'ملاحظات الطبيب', border: OutlineInputBorder()), maxLines: 4),
          const SizedBox(height: 12),
          ElevatedButton(onPressed: _save, child: const Text('حفظ')),
        ]),
      ),
    );
  }
}
