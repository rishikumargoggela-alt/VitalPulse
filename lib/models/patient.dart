class Patient {
  Patient({
    this.id,
    required this.patientCode,
    required this.name,
    required this.age,
    required this.gender,
    this.createdAt,
  });

  final int? id;
  final String patientCode;
  final String name;
  final int age;
  final String gender;
  final DateTime? createdAt;

  Patient copyWith({
    int? id,
    String? patientCode,
    String? name,
    int? age,
    String? gender,
    DateTime? createdAt,
  }) {
    return Patient(
      id: id ?? this.id,
      patientCode: patientCode ?? this.patientCode,
      name: name ?? this.name,
      age: age ?? this.age,
      gender: gender ?? this.gender,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'patient_code': patientCode,
      'name': name,
      'age': age,
      'gender': gender,
      'created_at': (createdAt ?? DateTime.now()).toIso8601String(),
    };
  }

  factory Patient.fromMap(Map<String, Object?> map) {
    return Patient(
      id: map['id'] as int?,
      patientCode: map['patient_code'] as String,
      name: map['name'] as String,
      age: map['age'] as int,
      gender: map['gender'] as String,
      createdAt: DateTime.tryParse(map['created_at'] as String? ?? ''),
    );
  }
}
