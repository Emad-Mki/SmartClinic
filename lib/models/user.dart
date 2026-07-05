class UserModel {
  int? id;
  String fullName;
  String email;
  String password;
  String role; // 'doctor' or 'patient'

  UserModel({
    this.id,
    required this.fullName,
    required this.email,
    required this.password,
    required this.role,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'full_name': fullName,
      'email': email,
      'password': password,
      'role': role,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> m) => UserModel(
        id: m['id'] as int?,
        fullName: m['full_name'] as String,
        email: m['email'] as String,
        password: m['password'] as String,
        role: m['role'] as String,
      );
}
