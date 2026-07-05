import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import '../repositories/auth_repository.dart';

class AuthProvider extends ChangeNotifier {
  final AuthRepository _repo = AuthRepository();
  UserModel? user;
  bool loading = false;

  Future<bool> login(String email, String password) async {
    loading = true;
    notifyListeners();
    final u = await _repo.login(email, password);
    loading = false;
    if (u != null) {
      user = u;
      final prefs = await SharedPreferences.getInstance();
      prefs.setInt('user_id', u.id!);
      prefs.setString('role', u.role);
      prefs.setString('user_name', u.fullName);
      notifyListeners();
      return true;
    }
    notifyListeners();
    return false;
  }

  Future<void> logout() async {
    user = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_id');
    await prefs.remove('role');
    await prefs.remove('user_name');
    notifyListeners();
  }

  Future<bool> register(UserModel u, {double? fee, int? specialtyId}) async {
    final exists = await _repo.emailExists(u.email);
    if (exists) return false;
    final id = await _repo.register(u, doctorFee: fee, specialtyId: specialtyId);
    return id > 0;
  }
}
