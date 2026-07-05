import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/constants.dart';
import '../core/routes.dart';
import '../providers/data_provider.dart';
import '../models/doctor.dart';

class DoctorsListScreen extends StatefulWidget {
  const DoctorsListScreen({Key? key}) : super(key: key);

  @override
  State<DoctorsListScreen> createState() => _DoctorsListScreenState();
}

class _DoctorsListScreenState extends State<DoctorsListScreen> {
  final TextEditingController _searchController = TextEditingController();
  int? _selectedSpecialtyId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<DataProvider>(context, listen: false).loadDoctors();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _filterDoctors() {
    final dataProvider = Provider.of<DataProvider>(context, listen: false);
    if (_searchController.text.isNotEmpty) {
      dataProvider.searchDoctors(_searchController.text);
    } else {
      dataProvider.loadDoctors(specialtyId: _selectedSpecialtyId);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('قائمة الأطباء'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // حقل البحث
                TextField(
                  controller: _searchController,
                  decoration: const InputDecoration(
                    labelText: 'بحث بالاسم',
                    prefixIcon: Icon(Icons.search),
                  ),
                  onChanged: (value) => _filterDoctors(),
                ),
                const SizedBox(height: 12),
                // فلتر التخصص
                Consumer<DataProvider>(
                  builder: (context, dataProvider, child) {
                    return DropdownButtonFormField<int?>(
                      value: _selectedSpecialtyId,
                      decoration: const InputDecoration(
                        labelText: 'فلترة حسب التخصص',
                        prefixIcon: Icon(Icons.filter_list),
                      ),
                      items: [
                        const DropdownMenuItem(value: null, child: Text('كل التخصصات')),
                        ...dataProvider.specialties.map((specialty) {
                          return DropdownMenuItem(
                            value: specialty.id,
                            child: Text(specialty.name),
                          );
                        }),
                      ],
                      onChanged: (value) {
                        setState(() {
                          _selectedSpecialtyId = value;
                        });
                        _filterDoctors();
                      },
                    );
                  },
                ),
              ],
            ),
          ),
          Expanded(
            child: Consumer<DataProvider>(
              builder: (context, dataProvider, child) {
                if (dataProvider.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (dataProvider.doctors.isEmpty) {
                  return const Center(
                    child: Text('لا يوجد أطباء', style: TextStyle(fontFamily: 'Cairo')),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: dataProvider.doctors.length,
                  itemBuilder: (context, index) {
                    final doctor = dataProvider.doctors[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: AppColors.primary,
                          child: const Icon(Icons.person, color: Colors.white),
                        ),
                        title: Text(
                          doctor.doctorName ?? 'طبيب',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontFamily: 'Cairo'),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 4),
                            Text('التخصص: ${doctor.specialtyName ?? '-'}'),
                            Text(
                              'سعر الكشفية: ${doctor.consultationFee} ريال',
                              style: const TextStyle(color: AppColors.accent),
                            ),
                          ],
                        ),
                        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                        onTap: () {
                          Navigator.pushNamed(
                            context,
                            AppRoutes.doctorDetails,
                            arguments: doctor.id,
                          );
                        },
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
