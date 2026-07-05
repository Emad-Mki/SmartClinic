class User {
  final int? id;
  final String fullName;
  final String email;
  final String password;
  final String role; // 'doctor' or 'patient'

  User({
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

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'],
      fullName: map['full_name'],
      email: map['email'],
      password: map['password'],
      role: map['role'],
    );
  }
}
