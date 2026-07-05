import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../repositories/appointment_repository.dart';
import '../../models/appointment.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BookAppointmentScreen extends StatefulWidget {
  const BookAppointmentScreen({super.key});
  @override
  State<BookAppointmentScreen> createState() => _BookAppointmentScreenState();
}
class _BookAppointmentScreenState extends State<BookAppointmentScreen> {
  DateTime? selectedDate;
  TimeOfDay? selectedTime;
  final _notes = TextEditingController();
  final repo = AppointmentRepository();

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
    final doctorId = args['doctor_id'] as int;
    return Scaffold(
      appBar: AppBar(title: const Text('حجز موعد')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          ListTile(
            title: const Text('اختر التاريخ'),
            subtitle: Text(selectedDate == null ? 'لم يتم الاختيار' : DateFormat('yyyy-MM-dd').format(selectedDate!)),
            trailing: IconButton(icon: const Icon(Icons.calendar_today), onPressed: _pickDate),
          ),
          ListTile(
            title: const Text('اختر الوقت'),
            subtitle: Text(selectedTime == null ? 'لم يتم الاختيار' : selectedTime!.format(context)),
            trailing: IconButton(icon: const Icon(Icons.access_time), onPressed: _pickTime),
          ),
          TextField(controller: _notes, decoration: const InputDecoration(labelText: 'ملاحظات', border: OutlineInputBorder()), maxLines: 3),
          const SizedBox(height: 12),
          ElevatedButton(onPressed: () async {
            if (selectedDate == null || selectedTime == null) {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('اختر التاريخ والوقت')));
              return;
            }
            final dt = DateTime(selectedDate!.year, selectedDate!.month, selectedDate!.day, selectedTime!.hour, selectedTime!.minute);
            if (dt.isBefore(DateTime.now())) {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('لا يمكن الحجز في الماضي')));
              return;
            }
            final prefs = await SharedPreferences.getInstance();
            final patientId = prefs.getInt('user_id');
            if (patientId == null) return;
            final appt = Appointment(patientId: patientId, doctorId: doctorId, appointmentDate: dt.toIso8601String(), status: 'pending');
            await repo.createAppointment(appt);
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم ارسال طلب الحجز')));
            Navigator.pop(context);
          }, child: const Text('حجز')),
        ]),
      ),
    );
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final d = await showDatePicker(context: context, initialDate: now, firstDate: now, lastDate: now.add(const Duration(days: 365)));
    if (d != null) setState(() => selectedDate = d);
  }

  Future<void> _pickTime() async {
    final t = await showTimePicker(context: context, initialTime: TimeOfDay.now());
    if (t != null) setState(() => selectedTime = t);
  }
}
