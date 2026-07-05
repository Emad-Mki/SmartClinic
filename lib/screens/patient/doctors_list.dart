import 'package:flutter/material.dart';
import '../../repositories/doctor_repository.dart';
import '../../core/routes.dart';

class DoctorsListScreen extends StatefulWidget {
  const DoctorsListScreen({super.key});
  @override
  State<DoctorsListScreen> createState() => _DoctorsListScreenState();
}
class _DoctorsListScreenState extends State<DoctorsListScreen> {
  final repo = DoctorRepository();
  List<Map<String, dynamic>> doctors = [];
  String query = '';
  int? selectedSpecialty;
  List<Map<String, dynamic>> specialties = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    specialties = await repo.fetchSpecialties();
    doctors = await repo.fetchAllDoctors();
    setState(() {});
  }

  Future<void> _search() async {
    doctors = await repo.fetchAllDoctors(nameQuery: query, specialtyId: selectedSpecialty);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('قائمة الأطباء')),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(children: [
          Row(children: [
            Expanded(child: TextField(decoration: const InputDecoration(labelText: 'بحث بالاسم', border: OutlineInputBorder()), onChanged: (v){ query = v; })),
            const SizedBox(width: 8),
            ElevatedButton(onPressed: _search, child: const Text('بحث'))
          ]),
          const SizedBox(height: 8),
          DropdownButton<int?>(
            value: selectedSpecialty,
            items: [const DropdownMenuItem(value: null, child: Text('الكل'))] +
                specialties.map((s) => DropdownMenuItem(value: s['id'] as int, child: Text(s['name'] as String))).toList(),
            onChanged: (v) { selectedSpecialty = v; _search(); },
          ),
          const SizedBox(height: 8),
          Expanded(
            child: doctors.isEmpty ? const Center(child: Text('لا توجد نتائج')) : ListView.builder(
              itemCount: doctors.length,
              itemBuilder: (ctx, i){
                final d = doctors[i];
                return ListTile(
                  title: Text(d['full_name']),
                  subtitle: Text('${d['specialty']} - ${d['consultation_fee'].toString()} ريال'),
                  onTap: () => Navigator.pushNamed(context, Routes.doctorDetails, arguments: d),
                );
              },
            ),
          ),
        ]),
      ),
    );
  }
}
