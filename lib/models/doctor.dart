class Doctor {
  int? id;
  int userId;
  int specialtyId;
  double consultationFee;
  Doctor({this.id, required this.userId, required this.specialtyId, required this.consultationFee});

  factory Doctor.fromMap(Map<String, dynamic> m) => Doctor(
        id: m['id'] as int?,
        userId: m['user_id'] as int,
        specialtyId: m['specialty_id'] as int,
        consultationFee: (m['consultation_fee'] as num).toDouble(),
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'user_id': userId,
        'specialty_id': specialtyId,
        'consultation_fee': consultationFee,
      };
}
