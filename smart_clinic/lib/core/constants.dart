import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFF2196F3); // أزرق طبي
  static const Color secondary = Color(0xFF607D8B); // فضي
  static const Color accent = Color(0xFF4CAF50); // أخضر للنجاح
  static const Color error = Color(0xFFF44336); // أحمر للأخطاء
  static const Color warning = Color(0xFFFF9800); // برتقالي للتحذيرات
  static const Color background = Color(0xFFF5F5F5);
  static const Color cardBackground = Colors.white;
  static const Color textPrimary = Color(0xFF212121);
  static const Color textSecondary = Color(0xFF757575);
}

class AppConstants {
  static const String appName = 'العيادة الذكية';
  static const int minPasswordLength = 6;
  
  // مفاتيح التخزين المؤقت
  static const String keyUserId = 'user_id';
  static const String keyUserRole = 'user_role';
  static const String keyUserName = 'user_name';
  static const String keyIsLoggedIn = 'is_logged_in';
}
