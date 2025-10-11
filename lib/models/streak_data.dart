class StreakData {
  final int? id;
  final int currentStreak;
  final int longestStreak;
  final DateTime lastActiveDate;
  final int totalDaysActive;
  final DateTime streakStartDate;

  StreakData({
    this.id,
    required this.currentStreak,
    required this.longestStreak,
    required this.lastActiveDate,
    required this.totalDaysActive,
    required this.streakStartDate,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'current_streak': currentStreak,
      'longest_streak': longestStreak,
      'last_active_date': lastActiveDate.toIso8601String(),
      'total_days_active': totalDaysActive,
      'streak_start_date': streakStartDate.toIso8601String(),
    };
  }

  factory StreakData.fromMap(Map<String, dynamic> map) {
    return StreakData(
      id: map['id'],
      currentStreak: map['current_streak'] ?? 0,
      longestStreak: map['longest_streak'] ?? 0,
      lastActiveDate: DateTime.parse(map['last_active_date']),
      totalDaysActive: map['total_days_active'] ?? 0,
      streakStartDate: DateTime.parse(map['streak_start_date']),
    );
  }

  StreakData copyWith({
    int? id,
    int? currentStreak,
    int? longestStreak,
    DateTime? lastActiveDate,
    int? totalDaysActive,
    DateTime? streakStartDate,
  }) {
    return StreakData(
      id: id ?? this.id,
      currentStreak: currentStreak ?? this.currentStreak,
      longestStreak: longestStreak ?? this.longestStreak,
      lastActiveDate: lastActiveDate ?? this.lastActiveDate,
      totalDaysActive: totalDaysActive ?? this.totalDaysActive,
      streakStartDate: streakStartDate ?? this.streakStartDate,
    );
  }

  static String getStreakMessage(int streak) {
    if (streak == 0) return "Start your journey! 🌱";
    if (streak == 1) return "Great start! 🔥";
    if (streak < 7) return "Building momentum! 💪";
    if (streak < 30) return "On fire! 🔥🔥";
    if (streak < 100) return "Unstoppable! 🚀";
    return "Legend! 👑";
  }

  static String getStreakEmoji(int streak) {
    if (streak == 0) return "🌱";
    if (streak < 7) return "🔥";
    if (streak < 30) return "💪";
    if (streak < 100) return "🚀";
    return "👑";
  }
}