class MealEntry {
  final int? id;
  final String name;
  final double calories;
  final double? protein; // in grams
  final double? carbs; // in grams
  final double? fats; // in grams
  final String mealType; // breakfast, lunch, dinner, snack
  final DateTime date;
  final String? note;
  final DateTime createdAt;

  MealEntry({
    this.id,
    required this.name,
    required this.calories,
    this.protein,
    this.carbs,
    this.fats,
    required this.mealType,
    required this.date,
    this.note,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'calories': calories,
      'protein': protein,
      'carbs': carbs,
      'fats': fats,
      'mealType': mealType,
      'date': date.toIso8601String(),
      'note': note,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory MealEntry.fromMap(Map<String, dynamic> map) {
    return MealEntry(
      id: map['id'],
      name: map['name'],
      calories: map['calories'],
      protein: map['protein'],
      carbs: map['carbs'],
      fats: map['fats'],
      mealType: map['mealType'],
      date: DateTime.parse(map['date']),
      note: map['note'],
      createdAt: DateTime.parse(map['createdAt']),
    );
  }

  MealEntry copyWith({
    int? id,
    String? name,
    double? calories,
    double? protein,
    double? carbs,
    double? fats,
    String? mealType,
    DateTime? date,
    String? note,
    DateTime? createdAt,
  }) {
    return MealEntry(
      id: id ?? this.id,
      name: name ?? this.name,
      calories: calories ?? this.calories,
      protein: protein ?? this.protein,
      carbs: carbs ?? this.carbs,
      fats: fats ?? this.fats,
      mealType: mealType ?? this.mealType,
      date: date ?? this.date,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  static List<String> get mealTypes => ['Breakfast', 'Lunch', 'Dinner', 'Snack'];
}
