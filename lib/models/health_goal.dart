class HealthGoal {
  final int? id;
  final int dailyStepsGoal;
  final double dailyCaloriesGoal;
  final double? targetWeight;
  final double dailyWaterGoal; // in liters
  final DateTime createdAt;
  final DateTime updatedAt;

  HealthGoal({
    this.id,
    this.dailyStepsGoal = 10000,
    this.dailyCaloriesGoal = 2000,
    this.targetWeight,
    this.dailyWaterGoal = 2.5,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'dailyStepsGoal': dailyStepsGoal,
      'dailyCaloriesGoal': dailyCaloriesGoal,
      'targetWeight': targetWeight,
      'dailyWaterGoal': dailyWaterGoal,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory HealthGoal.fromMap(Map<String, dynamic> map) {
    return HealthGoal(
      id: map['id'],
      dailyStepsGoal: map['dailyStepsGoal'],
      dailyCaloriesGoal: map['dailyCaloriesGoal'],
      targetWeight: map['targetWeight'],
      dailyWaterGoal: map['dailyWaterGoal'],
      createdAt: DateTime.parse(map['createdAt']),
      updatedAt: DateTime.parse(map['updatedAt']),
    );
  }

  HealthGoal copyWith({
    int? id,
    int? dailyStepsGoal,
    double? dailyCaloriesGoal,
    double? targetWeight,
    double? dailyWaterGoal,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return HealthGoal(
      id: id ?? this.id,
      dailyStepsGoal: dailyStepsGoal ?? this.dailyStepsGoal,
      dailyCaloriesGoal: dailyCaloriesGoal ?? this.dailyCaloriesGoal,
      targetWeight: targetWeight ?? this.targetWeight,
      dailyWaterGoal: dailyWaterGoal ?? this.dailyWaterGoal,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
