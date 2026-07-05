import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/custom_button.dart';
import '../../providers/auth_provider.dart';
import '../../core/routes.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}
class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    return Scaffold(
      appBar: AppBar(title: const Text('تسجيل الدخول')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(children: [
            CustomTextField(
              label: 'البريد الإلكتروني',
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              validator: (v) {
                if (v == null || v.isEmpty) return 'البريد مطلوب';
                if (!v.contains('@') || !v.contains('.')) return 'بريد غير صحيح';
                return null;
              },
            ),
            const SizedBox(height: 12),
            CustomTextField(
              label: 'كلمة المرور',
              controller: _password,
              obscure: true,
              validator: (v) {
                if (v == null || v.isEmpty) return 'كلمة المرور مطلوبة';
                if (v.length < 6) return '6 أحرف على الأقل';
                return null;
              },
            ),
            const SizedBox(height: 16),
            CustomButton(
              text: 'تسجيل الدخول',
              loading: auth.loading,
              onPressed: () async {
                if (!_formKey.currentState!.validate()) return;
                final ok = await auth.login(_email.text.trim(), _password.text.trim());
                if (!ok) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('بيانات غير صحيحة')));
                } else {
                  if (auth.user!.role == 'doctor') {
                    Navigator.pushReplacementNamed(context, Routes.doctorDashboard);
                  } else {
                    Navigator.pushReplacementNamed(context, Routes.patientDashboard);
                  }
                }
              },
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => Navigator.pushNamed(context, Routes.register),
              child: const Text('إنشاء حساب جديد'),
            ),
          ]),
        ),
      ),
    );
  }
}
