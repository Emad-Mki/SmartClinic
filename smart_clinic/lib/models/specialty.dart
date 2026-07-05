class Specialty {
  final int? id;
  final String name;

  Specialty({
    this.id,
    required this.name,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
    };
  }

  factory Specialty.fromMap(Map<String, dynamic> map) {
    return Specialty(
      id: map['id'],
      name: map['name'],
    );
  }
}
