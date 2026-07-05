import 'package:flutter/material.dart';
import '../../core/routes.dart';

class DoctorDetailsScreen extends StatelessWidget {
  const DoctorDetailsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>?;
    if (args == null) return const Scaffold(body: Center(child: Text('لا يوجد طبيب')));
    return Scaffold(
      appBar: AppBar(title: const Text('تفاصيل الطبيب')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('د. ${args['full_name']}', style: const TextStyle(fontSize: 22)),
          const SizedBox(height: 8),
          Text('التخصص: ${args['specialty']}'),
          const SizedBox(height: 8),
          Text('سعر الكشف: ${args['consultation_fee']}'),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => Navigator.pushNamed(context, Routes.bookAppointment, arguments: args),
            child: const Text('حجز موعد'),
          )
        ]),
      ),
    );
  }
}
