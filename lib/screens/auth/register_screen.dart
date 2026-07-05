import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/custom_button.dart';
import '../../providers/auth_provider.dart';
import '../../repositories/doctor_repository.dart';
import '../../models/user.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}
class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullName = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  String role = 'patient';
  int? selectedSpecialty;
  double? fee;
  List<Map<String, dynamic>> specialties = [];

  @override
  void initState() {
    super.initState();
    _loadSpecialties();
  }

  Future<void> _loadSpecialties() async {
    specialties = await DoctorRepository().fetchSpecialties();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    return Scaffold(
      appBar: AppBar(title: const Text('إنشاء حساب')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(children: [
            CustomTextField(label: 'الاسم الكامل', controller: _fullName, validator: (v) => v==null||v.isEmpty?'مطلوب':'' ),
            const SizedBox(height: 8),
            CustomTextField(label: 'البريد الإلكتروني', controller: _email, keyboardType: TextInputType.emailAddress, validator: (v){
              if (v==null||v.isEmpty) return 'مطلوب';
              if (!v.contains('@')) return 'بريد غير صحيح';
              return null;
            }),
            const SizedBox(height: 8),
            CustomTextField(label: 'كلمة المرور', controller: _password, obscure: true, validator: (v){
              if (v==null||v.isEmpty) return 'مطلوب';
              if (v.length<6) return '6 أحرف على الأقل';
              return null;
            }),
            const SizedBox(height: 8),
            CustomTextField(label: 'تأكيد كلمة المرور', controller: _confirm, obscure: true, validator: (v){
              if (v==null||v.isEmpty) return 'مطلوب';
              if (v != _password.text) return 'كلمتا المرور غير متطابقتين';
              return null;
            }),
            const SizedBox(height: 12),
            Row(children: [
              const Text('الدور: '),
              DropdownButton<String>(
                value: role,
                items: const [
                  DropdownMenuItem(value: 'patient', child: Text('مريض')),
                  DropdownMenuItem(value: 'doctor', child: Text('طبيب')),
                ],
                onChanged: (v) {
                  if (v != null) setState(() => role = v);
                },
              ),
            ]),
            if (role == 'doctor') ...[
              const SizedBox(height: 8),
              DropdownButtonFormField<int>(
                value: selectedSpecialty,
                items: specialties.map((s) => DropdownMenuItem(value: s['id'] as int, child: Text(s['name'] as String))).toList(),
                onChanged: (v) => setState(() => selectedSpecialty = v),
                decoration: const InputDecoration(labelText: 'التخصص', border: OutlineInputBorder()),
                validator: (v){ if (v==null) return 'اختر تخصص'; return null; },
              ),
              const SizedBox(height: 8),
              TextFormField(
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'سعر الكشف', border: OutlineInputBorder()),
                onChanged: (v) => fee = double.tryParse(v),
                validator: (v){ if (v==null||v.isEmpty) return 'أدخل سعر'; if (double.tryParse(v)==null) return 'أدخل رقم صحيح'; return null; },
              ),
            ],
            const SizedBox(height: 12),
            CustomButton(
              text: 'تسجيل',
              loading: auth.loading,
              onPressed: () async {
                if (!_formKey.currentState!.validate()) return;
                final ok = await auth.register(
                  // create user
                  UserModel(fullName: _fullName.text.trim(), email: _email.text.trim(), password: _password.text.trim(), role: role),
                  fee: fee,
                  specialtyId: selectedSpecialty,
                );
                if (!ok) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('البريد مستخدم بالفعل')));
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم التسجيل بنجاح')));
                  Navigator.pop(context);
                }
              },
            )
          ]),
        ),
      ),
    );
  }
}
