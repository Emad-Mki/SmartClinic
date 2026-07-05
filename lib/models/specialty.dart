class Specialty {
  int? id;
  String name;
  Specialty({this.id, required this.name});
  factory Specialty.fromMap(Map<String, dynamic> m) => Specialty(
        id: m['id'] as int?,
        name: m['name'] as String,
      );
  Map<String, dynamic> toMap() => {'id': id, 'name': name};
}
