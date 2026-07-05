import 'package:flutter/material.dart';

class AppointmentCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String status;
  final VoidCallback? onCancel;
  const AppointmentCard({super.key, required this.title, required this.subtitle, required this.status, this.onCancel});

  Color _statusColor() {
    switch (status) {
      case 'pending':
        return Colors.orange;
      case 'confirmed':
        return Colors.green;
      case 'completed':
        return Colors.grey;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.blue;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(status, style: TextStyle(color: _statusColor())),
            if (onCancel != null) TextButton(onPressed: onCancel, child: const Text('إلغاء'))
          ],
        ),
      ),
    );
  }
}
