class ExpenseCategory {
  final int? id;
  final String name;
  final String icon;
  final String color;
  final bool isDefault;
  final DateTime createdAt;

  ExpenseCategory({
    this.id,
    required this.name,
    required this.icon,
    required this.color,
    this.isDefault = false,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'icon': icon,
      'color': color,
      'isDefault': isDefault ? 1 : 0,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory ExpenseCategory.fromMap(Map<String, dynamic> map) {
    return ExpenseCategory(
      id: map['id'],
      name: map['name'],
      icon: map['icon'],
      color: map['color'],
      isDefault: map['isDefault'] == 1,
      createdAt: DateTime.parse(map['createdAt']),
    );
  }

  ExpenseCategory copyWith({
    int? id,
    String? name,
    String? icon,
    String? color,
    bool? isDefault,
    DateTime? createdAt,
  }) {
    return ExpenseCategory(
      id: id ?? this.id,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      isDefault: isDefault ?? this.isDefault,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  // Default categories
  static List<ExpenseCategory> getDefaultCategories() {
    return [
      ExpenseCategory(
        name: 'Grocery',
        icon: '🛒',
        color: '4CAF50',
        isDefault: true,
      ),
      ExpenseCategory(
        name: 'Food',
        icon: '🍔',
        color: 'FF9800',
        isDefault: true,
      ),
      ExpenseCategory(
        name: 'Bills',
        icon: '📄',
        color: 'F44336',
        isDefault: true,
      ),
      ExpenseCategory(
        name: 'EMIs',
        icon: '💳',
        color: '9C27B0',
        isDefault: true,
      ),
      ExpenseCategory(
        name: 'Investment',
        icon: '📈',
        color: '2196F3',
        isDefault: true,
      ),
      ExpenseCategory(
        name: 'Rent',
        icon: '🏠',
        color: '795548',
        isDefault: true,
      ),
      ExpenseCategory(
        name: 'Car/Bike',
        icon: '🚗',
        color: '607D8B',
        isDefault: true,
      ),
      ExpenseCategory(
        name: 'Entertainment',
        icon: '🎬',
        color: 'E91E63',
        isDefault: true,
      ),
      ExpenseCategory(
        name: 'Healthcare',
        icon: '⚕️',
        color: '00BCD4',
        isDefault: true,
      ),
      ExpenseCategory(
        name: 'Education',
        icon: '📚',
        color: '3F51B5',
        isDefault: true,
      ),
      ExpenseCategory(
        name: 'Shopping',
        icon: '🛍️',
        color: 'FF5722',
        isDefault: true,
      ),
      ExpenseCategory(
        name: 'Travel',
        icon: '✈️',
        color: '009688',
        isDefault: true,
      ),
      ExpenseCategory(
        name: 'Misc',
        icon: '📦',
        color: '9E9E9E',
        isDefault: true,
      ),
    ];
  }
}
