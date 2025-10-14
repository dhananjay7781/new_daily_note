class StepEntry {
  final int? id;
  final int steps;
  final DateTime date;
  final double? distance; // in km
  final int? caloriesBurned;
  final DateTime createdAt;

  StepEntry({
    this.id,
    required this.steps,
    required this.date,
    this.distance,
    this.caloriesBurned,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'steps': steps,
      'date': date.toIso8601String(),
      'distance': distance,
      'caloriesBurned': caloriesBurned,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory StepEntry.fromMap(Map<String, dynamic> map) {
    return StepEntry(
      id: map['id'],
      steps: map['steps'],
      date: DateTime.parse(map['date']),
      distance: map['distance'],
      caloriesBurned: map['caloriesBurned'],
      createdAt: DateTime.parse(map['createdAt']),
    );
  }

  StepEntry copyWith({
    int? id,
    int? steps,
    DateTime? date,
    double? distance,
    int? caloriesBurned,
    DateTime? createdAt,
  }) {
    return StepEntry(
      id: id ?? this.id,
      steps: steps ?? this.steps,
      date: date ?? this.date,
      distance: distance ?? this.distance,
      caloriesBurned: caloriesBurned ?? this.caloriesBurned,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
