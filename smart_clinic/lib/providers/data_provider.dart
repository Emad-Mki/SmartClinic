import 'package:flutter/material.dart';
import '../models/doctor.dart';
import '../models/specialty.dart';
import '../repositories/doctor_repository.dart';

class DataProvider with ChangeNotifier {
  final DoctorRepository _doctorRepository = DoctorRepository();
  
  List<Specialty> _specialties = [];
  List<Doctor> _doctors = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Specialty> get specialties => _specialties;
  List<Doctor> get doctors => _doctors;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // تحميل التخصصات
  Future<void> loadSpecialties() async {
    _isLoading = true;
    notifyListeners();

    try {
      _specialties = await _doctorRepository.getAllSpecialties();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'فشل تحميل التخصصات';
      _isLoading = false;
      notifyListeners();
    }
  }

  // تحميل الأطباء مع فلتر اختياري حسب التخصص
  Future<void> loadDoctors({int? specialtyId}) async {
    _isLoading = true;
    notifyListeners();

    try {
      _doctors = await _doctorRepository.getAllDoctors(specialtyId: specialtyId);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'فشل تحميل الأطباء';
      _isLoading = false;
      notifyListeners();
    }
  }

  // البحث عن أطباء بالاسم
  Future<void> searchDoctors(String name) async {
    _isLoading = true;
    notifyListeners();

    try {
      _doctors = await _doctorRepository.searchDoctorsByName(name);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'فشل البحث';
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
