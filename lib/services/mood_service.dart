import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/mood_entry.dart';
import 'cross_platform_database.dart';

class MoodService {
  static final MoodService instance = MoodService._init();
  MoodService._init();

  final CrossPlatformDatabaseHelper _dbHelper = CrossPlatformDatabaseHelper.instance;

  Future<void> saveMoodEntry(MoodEntry moodEntry) async {
    if (kIsWeb) {
      await _saveWebMoodEntry(moodEntry);
      return;
    }

    final db = await _dbHelper.database;
    await db.insert('mood_entries', moodEntry.toMap());
  }

  Future<void> _saveWebMoodEntry(MoodEntry moodEntry) async {
    final prefs = await SharedPreferences.getInstance();
    
    // Get existing entries
    final existingEntries = await getAllMoodEntries();
    
    // Add new entry
    final newEntry = MoodEntry(
      id: existingEntries.length + 1,
      mood: moodEntry.mood,
      note: moodEntry.note,
      date: moodEntry.date,
      createdAt: moodEntry.createdAt,
    );
    existingEntries.add(newEntry);
    
    // Save back to preferences
    final entryMaps = existingEntries.map((e) => e.toMap()).toList();
    await prefs.setString('mood_entries', json.encode(entryMaps));
  }

  Future<void> updateMoodEntry(int id, MoodEntry moodEntry) async {
    if (kIsWeb) {
      await _updateWebMoodEntry(id, moodEntry);
      return;
    }

    final db = await _dbHelper.database;
    await db.update(
      'mood_entries',
      moodEntry.toMap(),
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> _updateWebMoodEntry(int id, MoodEntry moodEntry) async {
    final prefs = await SharedPreferences.getInstance();
    final existingEntries = await getAllMoodEntries();
    
    final index = existingEntries.indexWhere((entry) => entry.id == id);
    if (index != -1) {
      existingEntries[index] = MoodEntry(
        id: id,
        mood: moodEntry.mood,
        note: moodEntry.note,
        date: moodEntry.date,
        createdAt: moodEntry.createdAt,
      );
      
      final entryMaps = existingEntries.map((e) => e.toMap()).toList();
      await prefs.setString('mood_entries', json.encode(entryMaps));
    }
  }

  Future<List<MoodEntry>> getAllMoodEntries() async {
    if (kIsWeb) {
      return _getWebMoodEntries();
    }

    final db = await _dbHelper.database;
    final entryMaps = await db.query('mood_entries', orderBy: 'date DESC');
    
    return entryMaps.map((map) => MoodEntry.fromMap(map)).toList();
  }

  Future<List<MoodEntry>> _getWebMoodEntries() async {
    final prefs = await SharedPreferences.getInstance();
    final entriesJson = prefs.getString('mood_entries');
    
    if (entriesJson == null) return [];
    
    final entryMaps = List<Map<String, dynamic>>.from(json.decode(entriesJson));
    return entryMaps.map((map) => MoodEntry.fromMap(map)).toList();
  }

  Future<MoodEntry?> getTodaysMood() async {
    final today = DateTime.now();
    final allEntries = await getAllMoodEntries();
    
    for (final entry in allEntries) {
      if (_isSameDay(entry.date, today)) {
        return entry;
      }
    }
    
    return null;
  }

  Future<List<MoodEntry>> getRecentMoods(int days) async {
    final allEntries = await getAllMoodEntries();
    final cutoffDate = DateTime.now().subtract(Duration(days: days));
    
    return allEntries
        .where((entry) => entry.date.isAfter(cutoffDate))
        .take(days)
        .toList();
  }

  Future<List<MoodEntry>> getMoodsForDateRange(DateTime startDate, DateTime endDate) async {
    final allEntries = await getAllMoodEntries();
    
    return allEntries.where((entry) {
      return entry.date.isAfter(startDate.subtract(const Duration(days: 1))) &&
             entry.date.isBefore(endDate.add(const Duration(days: 1)));
    }).toList();
  }

  Future<Map<MoodType, int>> getMoodFrequency(int days) async {
    final recentMoods = await getRecentMoods(days);
    final frequency = <MoodType, int>{};
    
    for (final mood in MoodType.values) {
      frequency[mood] = 0;
    }
    
    for (final entry in recentMoods) {
      frequency[entry.mood] = (frequency[entry.mood] ?? 0) + 1;
    }
    
    return frequency;
  }

  Future<double> getAverageMoodScore(int days) async {
    final recentMoods = await getRecentMoods(days);
    
    if (recentMoods.isEmpty) return 0.0;
    
    double totalScore = 0;
    for (final entry in recentMoods) {
      totalScore += _getMoodScore(entry.mood);
    }
    
    return totalScore / recentMoods.length;
  }

  double _getMoodScore(MoodType mood) {
    switch (mood) {
      case MoodType.veryHappy:
      case MoodType.excited:
      case MoodType.energetic:
        return 5.0;
      case MoodType.happy:
      case MoodType.calm:
        return 4.0;
      case MoodType.neutral:
        return 3.0;
      case MoodType.sad:
      case MoodType.stressed:
        return 2.0;
      case MoodType.verySad:
      case MoodType.angry:
        return 1.0;
    }
  }

  Future<Map<String, dynamic>> getMoodAnalytics(int days) async {
    final recentMoods = await getRecentMoods(days);
    final frequency = await getMoodFrequency(days);
    final averageScore = await getAverageMoodScore(days);
    
    // Find most common mood
    MoodType? mostCommonMood;
    int maxCount = 0;
    frequency.forEach((mood, count) {
      if (count > maxCount) {
        maxCount = count;
        mostCommonMood = mood;
      }
    });
    
    // Calculate mood trend (comparing first half vs second half of period)
    String moodTrend = 'stable';
    if (recentMoods.length >= 4) {
      final firstHalf = recentMoods.sublist(recentMoods.length ~/ 2);
      final secondHalf = recentMoods.sublist(0, recentMoods.length ~/ 2);
      
      final firstHalfAvg = firstHalf.fold(0.0, (sum, entry) => sum + _getMoodScore(entry.mood)) / firstHalf.length;
      final secondHalfAvg = secondHalf.fold(0.0, (sum, entry) => sum + _getMoodScore(entry.mood)) / secondHalf.length;
      
      if (secondHalfAvg > firstHalfAvg + 0.5) {
        moodTrend = 'improving';
      } else if (secondHalfAvg < firstHalfAvg - 0.5) {
        moodTrend = 'declining';
      }
    }
    
    return {
      'totalEntries': recentMoods.length,
      'averageScore': averageScore,
      'mostCommonMood': mostCommonMood,
      'moodTrend': moodTrend,
      'frequency': frequency,
      'streakDays': await _calculateMoodStreak(),
    };
  }

  Future<int> _calculateMoodStreak() async {
    final allEntries = await getAllMoodEntries();
    if (allEntries.isEmpty) return 0;
    
    // Sort by date (most recent first)
    allEntries.sort((a, b) => b.date.compareTo(a.date));
    
    int streak = 0;
    DateTime? lastDate;
    
    for (final entry in allEntries) {
      final entryDate = DateTime(entry.date.year, entry.date.month, entry.date.day);
      
      if (lastDate == null) {
        // First entry
        final today = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
        if (entryDate.isAtSameMomentAs(today) || 
            entryDate.isAtSameMomentAs(today.subtract(const Duration(days: 1)))) {
          streak = 1;
          lastDate = entryDate;
        } else {
          break; // Too old, no current streak
        }
      } else {
        final expectedPreviousDate = lastDate.subtract(const Duration(days: 1));
        if (entryDate.isAtSameMomentAs(expectedPreviousDate)) {
          streak++;
          lastDate = entryDate;
        } else if (!entryDate.isAtSameMomentAs(lastDate)) {
          break; // Gap in streak
        }
      }
    }
    
    return streak;
  }

  bool _isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year && 
           date1.month == date2.month && 
           date1.day == date2.day;
  }
}