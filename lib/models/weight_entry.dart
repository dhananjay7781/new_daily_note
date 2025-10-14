class WeightEntry {
  final int? id;
  final double weight; // in kg
  final double? height; // in cm
  final DateTime date;
  final String? note;
  final DateTime createdAt;

  WeightEntry({
    this.id,
    required this.weight,
    this.height,
    required this.date,
    this.note,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  double? get bmi {
    if (height == null || height! <= 0) return null;
    final heightInMeters = height! / 100;
    return weight / (heightInMeters * heightInMeters);
  }

  String get bmiCategory {
    final bmiValue = bmi;
    if (bmiValue == null) return 'Unknown';
    if (bmiValue < 18.5) return 'Underweight';
    if (bmiValue < 25) return 'Normal';
    if (bmiValue < 30) return 'Overweight';
    return 'Obese';
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'weight': weight,
      'height': height,
      'date': date.toIso8601String(),
      'note': note,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory WeightEntry.fromMap(Map<String, dynamic> map) {
    return WeightEntry(
      id: map['id'],
      weight: map['weight'],
      height: map['height'],
      date: DateTime.parse(map['date']),
      note: map['note'],
      createdAt: DateTime.parse(map['createdAt']),
    );
  }

  WeightEntry copyWith({
    int? id,
    double? weight,
    double? height,
    DateTime? date,
    String? note,
    DateTime? createdAt,
  }) {
    return WeightEntry(
      id: id ?? this.id,
      weight: weight ?? this.weight,
      height: height ?? this.height,
      date: date ?? this.date,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
