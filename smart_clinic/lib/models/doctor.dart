import 'user.dart';
import 'specialty.dart';

class Doctor {
  final int? id;
  final int? userId;
  final int? specialtyId;
  final double consultationFee;
  
  // حقول مساعدة للعرض
  final String? doctorName;
  final String? specialtyName;

  Doctor({
    this.id,
    this.userId,
    this.specialtyId,
    required this.consultationFee,
    this.doctorName,
    this.specialtyName,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'specialty_id': specialtyId,
      'consultation_fee': consultationFee,
    };
  }

  factory Doctor.fromMap(Map<String, dynamic> map) {
    return Doctor(
      id: map['id'],
      userId: map['user_id'],
      specialtyId: map['specialty_id'],
      consultationFee: (map['consultation_fee'] is num) 
          ? (map['consultation_fee'] as num).toDouble() 
          : double.parse(map['consultation_fee'].toString()),
      doctorName: map['doctor_name'],
      specialtyName: map['specialty_name'],
    );
  }
}
