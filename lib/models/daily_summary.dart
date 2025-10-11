import 'package:dailynote/models/note.dart';
import 'package:dailynote/models/goal.dart';
import 'package:dailynote/models/mood_entry.dart';

class DailySummary {
  final DateTime date;
  final int totalTasks;
  final int completedTasks;
  final int newTasks;
  final int inProgressTasks;
  final int onHoldTasks;
  final int totalGoals;
  final int goalsWithProgress;
  final double averageGoalProgress;
  final int focusSessionsCompleted;
  final int totalFocusMinutes;
  final MoodEntry? dailyMood;
  final List<Note> topCompletedTasks;
  final List<Goal> goalsWorkedOn;
  final String motivationalMessage;

  DailySummary({
    required this.date,
    required this.totalTasks,
    required this.completedTasks,
    required this.newTasks,
    required this.inProgressTasks,
    required this.onHoldTasks,
    required this.totalGoals,
    required this.goalsWithProgress,
    required this.averageGoalProgress,
    required this.focusSessionsCompleted,
    required this.totalFocusMinutes,
    this.dailyMood,
    required this.topCompletedTasks,
    required this.goalsWorkedOn,
    required this.motivationalMessage,
  });

  double get taskCompletionRate {
    if (totalTasks == 0) return 0.0;
    return (completedTasks / totalTasks) * 100;
  }

  double get productivityScore {
    // Calculate productivity score based on multiple factors
    double taskScore = taskCompletionRate * 0.4;
    double goalScore = averageGoalProgress * 0.3;
    double focusScore = (focusSessionsCompleted * 10).clamp(0, 100) * 0.2;
    double moodBonus = dailyMood != null ? _getMoodBonus(dailyMood!.mood) : 0;
    
    return (taskScore + goalScore + focusScore + moodBonus).clamp(0, 100);
  }

  double _getMoodBonus(MoodType mood) {
    switch (mood) {
      case MoodType.veryHappy:
      case MoodType.excited:
      case MoodType.energetic:
        return 10;
      case MoodType.happy:
      case MoodType.calm:
        return 5;
      case MoodType.neutral:
        return 0;
      case MoodType.stressed:
        return -2;
      case MoodType.sad:
      case MoodType.angry:
        return -5;
      case MoodType.verySad:
        return -10;
    }
  }

  String get performanceLevel {
    if (productivityScore >= 90) return 'Outstanding';
    if (productivityScore >= 80) return 'Excellent';
    if (productivityScore >= 70) return 'Great';
    if (productivityScore >= 60) return 'Good';
    if (productivityScore >= 50) return 'Fair';
    return 'Needs Improvement';
  }

  String get performanceEmoji {
    if (productivityScore >= 90) return '🏆';
    if (productivityScore >= 80) return '⭐';
    if (productivityScore >= 70) return '🎯';
    if (productivityScore >= 60) return '👍';
    if (productivityScore >= 50) return '💪';
    return '🌱';
  }

  static String generateMotivationalMessage(double score, int completedTasks, int focusSessions) {
    if (score >= 90) {
      return "Incredible work today! You're absolutely crushing it! 🏆";
    } else if (score >= 80) {
      return "Amazing progress! You're on fire today! 🔥";
    } else if (score >= 70) {
      return "Great job! You're making solid progress! 🎯";
    } else if (score >= 60) {
      return "Good work! Keep building that momentum! 👍";
    } else if (score >= 50) {
      return "You're making progress! Every step counts! 💪";
    } else if (completedTasks > 0) {
      return "Good start! Tomorrow is a new opportunity! 🌅";
    } else {
      return "Every journey starts with a single step. You've got this! 🌱";
    }
  }

  Map<String, dynamic> toMap() {
    return {
      'date': date.toIso8601String(),
      'total_tasks': totalTasks,
      'completed_tasks': completedTasks,
      'new_tasks': newTasks,
      'in_progress_tasks': inProgressTasks,
      'on_hold_tasks': onHoldTasks,
      'total_goals': totalGoals,
      'goals_with_progress': goalsWithProgress,
      'average_goal_progress': averageGoalProgress,
      'focus_sessions_completed': focusSessionsCompleted,
      'total_focus_minutes': totalFocusMinutes,
      'motivational_message': motivationalMessage,
    };
  }

  factory DailySummary.fromMap(Map<String, dynamic> map) {
    return DailySummary(
      date: DateTime.parse(map['date']),
      totalTasks: map['total_tasks'] ?? 0,
      completedTasks: map['completed_tasks'] ?? 0,
      newTasks: map['new_tasks'] ?? 0,
      inProgressTasks: map['in_progress_tasks'] ?? 0,
      onHoldTasks: map['on_hold_tasks'] ?? 0,
      totalGoals: map['total_goals'] ?? 0,
      goalsWithProgress: map['goals_with_progress'] ?? 0,
      averageGoalProgress: map['average_goal_progress']?.toDouble() ?? 0.0,
      focusSessionsCompleted: map['focus_sessions_completed'] ?? 0,
      totalFocusMinutes: map['total_focus_minutes'] ?? 0,
      topCompletedTasks: [], // Will be populated separately
      goalsWorkedOn: [], // Will be populated separately
      motivationalMessage: map['motivational_message'] ?? '',
    );
  }
}