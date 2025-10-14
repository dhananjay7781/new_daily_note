class MonthlyIncome {
  final int? id;
  final double amount;
  final int month;
  final int year;
  final DateTime createdAt;

  MonthlyIncome({
    this.id,
    required this.amount,
    required this.month,
    required this.year,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'amount': amount,
      'month': month,
      'year': year,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory MonthlyIncome.fromMap(Map<String, dynamic> map) {
    return MonthlyIncome(
      id: map['id'],
      amount: map['amount'],
      month: map['month'],
      year: map['year'],
      createdAt: DateTime.parse(map['createdAt']),
    );
  }

  MonthlyIncome copyWith({
    int? id,
    double? amount,
    int? month,
    int? year,
    DateTime? createdAt,
  }) {
    return MonthlyIncome(
      id: id ?? this.id,
      amount: amount ?? this.amount,
      month: month ?? this.month,
      year: year ?? this.year,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
