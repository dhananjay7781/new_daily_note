import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/streak_data.dart';
import 'cross_platform_database.dart';

class StreakService {
  static final StreakService instance = StreakService._init();
  StreakService._init();

  final CrossPlatformDatabaseHelper _dbHelper = CrossPlatformDatabaseHelper.instance;

  Future<StreakData> getStreakData() async {
    if (kIsWeb) {
      return _getWebStreakData();
    }

    final db = await _dbHelper.database;
    final result = await db.query('streak_data', limit: 1);
    
    if (result.isNotEmpty) {
      return StreakData.fromMap(result.first);
    } else {
      // Initialize default streak data
      final defaultStreak = StreakData(
        currentStreak: 0,
        longestStreak: 0,
        lastActiveDate: DateTime.now(),
        totalDaysActive: 0,
        streakStartDate: DateTime.now(),
      );
      await _saveStreakData(defaultStreak);
      return defaultStreak;
    }
  }

  Future<StreakData> _getWebStreakData() async {
    final prefs = await SharedPreferences.getInstance();
    
    final currentStreak = prefs.getInt('streak_current') ?? 0;
    final longestStreak = prefs.getInt('streak_longest') ?? 0;
    final lastActiveString = prefs.getString('streak_last_active') ?? DateTime.now().toIso8601String();
    final totalDaysActive = prefs.getInt('streak_total_days') ?? 0;
    final streakStartString = prefs.getString('streak_start_date') ?? DateTime.now().toIso8601String();

    return StreakData(
      currentStreak: currentStreak,
      longestStreak: longestStreak,
      lastActiveDate: DateTime.parse(lastActiveString),
      totalDaysActive: totalDaysActive,
      streakStartDate: DateTime.parse(streakStartString),
    );
  }

  Future<void> _saveStreakData(StreakData streakData) async {
    if (kIsWeb) {
      await _saveWebStreakData(streakData);
      return;
    }

    final db = await _dbHelper.database;
    await db.delete('streak_data'); // Clear existing data
    await db.insert('streak_data', streakData.toMap());
  }

  Future<void> _saveWebStreakData(StreakData streakData) async {
    final prefs = await SharedPreferences.getInstance();
    
    await prefs.setInt('streak_current', streakData.currentStreak);
    await prefs.setInt('streak_longest', streakData.longestStreak);
    await prefs.setString('streak_last_active', streakData.lastActiveDate.toIso8601String());
    await prefs.setInt('streak_total_days', streakData.totalDaysActive);
    await prefs.setString('streak_start_date', streakData.streakStartDate.toIso8601String());
  }

  Future<StreakData> updateStreakForToday() async {
    final streakData = await getStreakData();
    final today = DateTime.now();
    final lastActive = streakData.lastActiveDate;
    
    // Check if we've already marked today as active
    if (_isSameDay(lastActive, today)) {
      return streakData; // Already updated today
    }

    // Check if this is consecutive day
    final daysDifference = _daysBetween(lastActive, today);
    
    StreakData updatedStreak;
    if (daysDifference == 1) {
      // Consecutive day - increment streak
      final newCurrentStreak = streakData.currentStreak + 1;
      updatedStreak = streakData.copyWith(
        currentStreak: newCurrentStreak,
        longestStreak: newCurrentStreak > streakData.longestStreak ? newCurrentStreak : streakData.longestStreak,
        lastActiveDate: today,
        totalDaysActive: streakData.totalDaysActive + 1,
      );
    } else if (daysDifference > 1) {
      // Broke the streak - reset to 1
      updatedStreak = streakData.copyWith(
        currentStreak: 1,
        lastActiveDate: today,
        totalDaysActive: streakData.totalDaysActive + 1,
        streakStartDate: today,
      );
    } else {
      // Same day or future date - shouldn't happen but handle gracefully
      updatedStreak = streakData;
    }

    await _saveStreakData(updatedStreak);
    return updatedStreak;
  }

  Future<bool> hasStreakBroken() async {
    final streakData = await getStreakData();
    final today = DateTime.now();
    final daysDifference = _daysBetween(streakData.lastActiveDate, today);
    
    // If more than 1 day has passed, streak is broken
    return daysDifference > 1;
  }

  Future<StreakData> resetStreak() async {
    final today = DateTime.now();
    final newStreak = StreakData(
      currentStreak: 0,
      longestStreak: 0,
      lastActiveDate: today,
      totalDaysActive: 0,
      streakStartDate: today,
    );
    
    await _saveStreakData(newStreak);
    return newStreak;
  }

  bool _isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year && 
           date1.month == date2.month && 
           date1.day == date2.day;
  }

  int _daysBetween(DateTime from, DateTime to) {
    from = DateTime(from.year, from.month, from.day);
    to = DateTime(to.year, to.month, to.day);
    return to.difference(from).inDays;
  }

  Future<bool> shouldShowStreakAnimation() async {
    // Check if we should show streak animation (new streak achievement)
    final streakData = await getStreakData();
    final lastActive = streakData.lastActiveDate;
    final today = DateTime.now();
    
    // Show animation if this is the first activity today and we have a streak
    return !_isSameDay(lastActive, today) && streakData.currentStreak >= 0;
  }

  Future<List<DateTime>> getStreakCalendarDays() async {
    final streakData = await getStreakData();
    final List<DateTime> activeDays = [];
    
    if (streakData.currentStreak > 0) {
      final today = DateTime.now();
      for (int i = 0; i < streakData.currentStreak; i++) {
        activeDays.add(today.subtract(Duration(days: i)));
      }
    }
    
    return activeDays;
  }
}