enum FocusSessionType { work, shortBreak, longBreak, custom }

enum FocusSessionStatus { notStarted, inProgress, paused, completed, cancelled }

class FocusSession {
  final int? id;
  final FocusSessionType type;
  final int durationMinutes;
  final DateTime startTime;
  final DateTime? endTime;
  final FocusSessionStatus status;
  final String? taskDescription;
  final String? notes;
  final int pauseCount;
  final int totalPauseTimeSeconds;

  FocusSession({
    this.id,
    required this.type,
    required this.durationMinutes,
    required this.startTime,
    this.endTime,
    required this.status,
    this.taskDescription,
    this.notes,
    this.pauseCount = 0,
    this.totalPauseTimeSeconds = 0,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'type': type.index,
      'duration_minutes': durationMinutes,
      'start_time': startTime.toIso8601String(),
      'end_time': endTime?.toIso8601String(),
      'status': status.index,
      'task_description': taskDescription,
      'notes': notes,
      'pause_count': pauseCount,
      'total_pause_time_seconds': totalPauseTimeSeconds,
    };
  }

  factory FocusSession.fromMap(Map<String, dynamic> map) {
    return FocusSession(
      id: map['id'],
      type: FocusSessionType.values[map['type']],
      durationMinutes: map['duration_minutes'],
      startTime: DateTime.parse(map['start_time']),
      endTime: map['end_time'] != null ? DateTime.parse(map['end_time']) : null,
      status: FocusSessionStatus.values[map['status']],
      taskDescription: map['task_description'],
      notes: map['notes'],
      pauseCount: map['pause_count'] ?? 0,
      totalPauseTimeSeconds: map['total_pause_time_seconds'] ?? 0,
    );
  }

  FocusSession copyWith({
    int? id,
    FocusSessionType? type,
    int? durationMinutes,
    DateTime? startTime,
    DateTime? endTime,
    FocusSessionStatus? status,
    String? taskDescription,
    String? notes,
    int? pauseCount,
    int? totalPauseTimeSeconds,
  }) {
    return FocusSession(
      id: id ?? this.id,
      type: type ?? this.type,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      status: status ?? this.status,
      taskDescription: taskDescription ?? this.taskDescription,
      notes: notes ?? this.notes,
      pauseCount: pauseCount ?? this.pauseCount,
      totalPauseTimeSeconds: totalPauseTimeSeconds ?? this.totalPauseTimeSeconds,
    );
  }

  Duration get actualDuration {
    if (endTime == null) return Duration.zero;
    return endTime!.difference(startTime) - Duration(seconds: totalPauseTimeSeconds);
  }

  static String getSessionTypeName(FocusSessionType type) {
    switch (type) {
      case FocusSessionType.work:
        return 'Work Session';
      case FocusSessionType.shortBreak:
        return 'Short Break';
      case FocusSessionType.longBreak:
        return 'Long Break';
      case FocusSessionType.custom:
        return 'Custom Session';
    }
  }

  static int getDefaultDuration(FocusSessionType type) {
    switch (type) {
      case FocusSessionType.work:
        return 25; // Pomodoro technique
      case FocusSessionType.shortBreak:
        return 5;
      case FocusSessionType.longBreak:
        return 15;
      case FocusSessionType.custom:
        return 30;
    }
  }
}