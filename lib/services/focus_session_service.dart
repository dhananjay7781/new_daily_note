import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/focus_session.dart';
import 'cross_platform_database.dart';

class FocusSessionService {
  static final FocusSessionService instance = FocusSessionService._init();
  FocusSessionService._init();

  final CrossPlatformDatabaseHelper _dbHelper = CrossPlatformDatabaseHelper.instance;

  Future<void> saveFocusSession(FocusSession session) async {
    if (kIsWeb) {
      await _saveWebFocusSession(session);
      return;
    }

    final db = await _dbHelper.database;
    await db.insert('focus_sessions', session.toMap());
  }

  Future<void> _saveWebFocusSession(FocusSession session) async {
    final prefs = await SharedPreferences.getInstance();
    
    // Get existing sessions
    final existingSessions = await getAllFocusSessions();
    
    // Add new session
    final newSession = session.copyWith(id: existingSessions.length + 1);
    existingSessions.add(newSession);
    
    // Save back to preferences
    final sessionMaps = existingSessions.map((s) => s.toMap()).toList();
    await prefs.setString('focus_sessions', json.encode(sessionMaps));
  }

  Future<List<FocusSession>> getAllFocusSessions() async {
    if (kIsWeb) {
      return _getWebFocusSessions();
    }

    final db = await _dbHelper.database;
    final sessionMaps = await db.query('focus_sessions', orderBy: 'start_time DESC');
    
    return sessionMaps.map((map) => FocusSession.fromMap(map)).toList();
  }

  Future<List<FocusSession>> _getWebFocusSessions() async {
    final prefs = await SharedPreferences.getInstance();
    final sessionsJson = prefs.getString('focus_sessions');
    
    if (sessionsJson == null) return [];
    
    final sessionMaps = List<Map<String, dynamic>>.from(json.decode(sessionsJson));
    return sessionMaps.map((map) => FocusSession.fromMap(map)).toList();
  }

  Future<List<FocusSession>> getSessionsForDate(DateTime date) async {
    final allSessions = await getAllFocusSessions();
    
    return allSessions.where((session) {
      return session.startTime.year == date.year &&
             session.startTime.month == date.month &&
             session.startTime.day == date.day;
    }).toList();
  }

  Future<List<FocusSession>> getCompletedSessions() async {
    final allSessions = await getAllFocusSessions();
    return allSessions.where((session) => session.status == FocusSessionStatus.completed).toList();
  }

  Future<int> getTotalFocusMinutesToday() async {
    final today = DateTime.now();
    final todaySessions = await getSessionsForDate(today);
    
    int totalMinutes = 0;
    for (final session in todaySessions) {
      if (session.status == FocusSessionStatus.completed) {
        totalMinutes += session.durationMinutes;
      }
    }
    
    return totalMinutes;
  }

  Future<int> getCompletedSessionsToday() async {
    final today = DateTime.now();
    final todaySessions = await getSessionsForDate(today);
    
    return todaySessions.where((session) => session.status == FocusSessionStatus.completed).length;
  }

  Future<Map<String, dynamic>> getFocusStatistics() async {
    final allSessions = await getAllFocusSessions();
    final completedSessions = allSessions.where((s) => s.status == FocusSessionStatus.completed);
    
    int totalSessions = completedSessions.length;
    int totalMinutes = completedSessions.fold(0, (sum, session) => sum + session.durationMinutes);
    
    // Calculate average session length
    double avgSessionLength = totalSessions > 0 ? totalMinutes / totalSessions : 0;
    
    // Calculate success rate (completed vs started)
    int startedSessions = allSessions.where((s) => s.status != FocusSessionStatus.notStarted).length;
    double successRate = startedSessions > 0 ? (totalSessions / startedSessions) * 100 : 0;
    
    // Find most productive time of day
    Map<int, int> hourlyStats = {};
    for (final session in completedSessions) {
      int hour = session.startTime.hour;
      hourlyStats[hour] = (hourlyStats[hour] ?? 0) + 1;
    }
    
    int mostProductiveHour = 9; // Default to 9 AM
    if (hourlyStats.isNotEmpty) {
      mostProductiveHour = hourlyStats.entries
          .reduce((a, b) => a.value > b.value ? a : b)
          .key;
    }
    
    return {
      'totalSessions': totalSessions,
      'totalMinutes': totalMinutes,
      'totalHours': (totalMinutes / 60).round(),
      'averageSessionLength': avgSessionLength.round(),
      'successRate': successRate.round(),
      'mostProductiveHour': mostProductiveHour,
      'currentStreak': await _calculateCurrentStreak(),
    };
  }

  Future<int> _calculateCurrentStreak() async {
    final allSessions = await getAllFocusSessions();
    final completedSessions = allSessions
        .where((s) => s.status == FocusSessionStatus.completed)
        .toList();
    
    if (completedSessions.isEmpty) return 0;
    
    // Sort by date
    completedSessions.sort((a, b) => b.startTime.compareTo(a.startTime));
    
    int streak = 0;
    DateTime? lastDate;
    
    for (final session in completedSessions) {
      final sessionDate = DateTime(
        session.startTime.year,
        session.startTime.month,
        session.startTime.day,
      );
      
      if (lastDate == null) {
        // First session
        final today = DateTime(
          DateTime.now().year,
          DateTime.now().month,
          DateTime.now().day,
        );
        
        if (sessionDate.isAtSameMomentAs(today) || 
            sessionDate.isAtSameMomentAs(today.subtract(const Duration(days: 1)))) {
          streak = 1;
          lastDate = sessionDate;
        } else {
          break; // Too old, no current streak
        }
      } else {
        final expectedPreviousDate = lastDate.subtract(const Duration(days: 1));
        if (sessionDate.isAtSameMomentAs(expectedPreviousDate)) {
          streak++;
          lastDate = sessionDate;
        } else if (!sessionDate.isAtSameMomentAs(lastDate)) {
          break; // Gap in streak
        }
      }
    }
    
    return streak;
  }
}