import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/constants.dart';
import '../models/user.dart';
import '../repositories/auth_repository.dart';

class AuthProvider with ChangeNotifier {
  final AuthRepository _authRepository = AuthRepository();
  
  User? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;

  User? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isLoggedIn => _currentUser != null;
  bool get isDoctor => _currentUser?.role == 'doctor';
  bool get isPatient => _currentUser?.role == 'patient';

  // تحميل حالة الجلسة المحفوظة
  Future<void> loadSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getInt(AppConstants.keyUserId);
      
      if (userId != null) {
        _isLoading = true;
        notifyListeners();
        
        final user = await _authRepository.getUserById(userId);
        if (user != null) {
          _currentUser = user;
        } else {
          await prefs.clear();
        }
        
        _isLoading = false;
        notifyListeners();
      }
    } catch (e) {
      _isLoading = false;
      notifyListeners();
    }
  }

  // تسجيل الدخول
  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _authRepository.login(email, password);
      
      if (result['success'] == true) {
        _currentUser = result['user'] as User;
        
        // حفظ الجلسة
        final prefs = await SharedPreferences.getInstance();
        await prefs.setInt(AppConstants.keyUserId, _currentUser!.id!);
        await prefs.setString(AppConstants.keyUserRole, _currentUser!.role);
        await prefs.setString(AppConstants.keyUserName, _currentUser!.fullName);
        await prefs.setBool(AppConstants.keyIsLoggedIn, true);
        
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = result['message'] as String;
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'حدث خطأ غير متوقع';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // إنشاء حساب جديد
  Future<bool> register({
    required String fullName,
    required String email,
    required String password,
    required String role,
    int? specialtyId,
    double? consultationFee,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _authRepository.register(
        fullName: fullName,
        email: email,
        password: password,
        role: role,
        specialtyId: specialtyId,
        consultationFee: consultationFee,
      );

      if (result['success'] == true) {
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = result['message'] as String;
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'حدث خطأ غير متوقع';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // تسجيل الخروج
  Future<void> logout() async {
    _currentUser = null;
    _errorMessage = null;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
