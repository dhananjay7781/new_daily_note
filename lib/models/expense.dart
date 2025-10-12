class Expense {
  final int? id;
  final int categoryId;
  final double amount;
  final String remark;
  final DateTime date;
  final DateTime createdAt;

  Expense({
    this.id,
    required this.categoryId,
    required this.amount,
    required this.remark,
    required this.date,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'categoryId': categoryId,
      'amount': amount,
      'remark': remark,
      'date': date.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Expense.fromMap(Map<String, dynamic> map) {
    return Expense(
      id: map['id'],
      categoryId: map['categoryId'],
      amount: map['amount'],
      remark: map['remark'],
      date: DateTime.parse(map['date']),
      createdAt: DateTime.parse(map['createdAt']),
    );
  }

  Expense copyWith({
    int? id,
    int? categoryId,
    double? amount,
    String? remark,
    DateTime? date,
    DateTime? createdAt,
  }) {
    return Expense(
      id: id ?? this.id,
      categoryId: categoryId ?? this.categoryId,
      amount: amount ?? this.amount,
      remark: remark ?? this.remark,
      date: date ?? this.date,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
