enum GoalDuration { yearly, monthly, weekly }

class GoalStep {
  final int id;
  final int goalId;
  final String description;
  bool isCompleted;
  DateTime? completedDate;

  GoalStep({
    required this.id,
    required this.goalId,
    required this.description,
    this.isCompleted = false,
    this.completedDate,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'goalId': goalId,
      'description': description,
      'isCompleted': isCompleted ? 1 : 0,
      'completedDate': completedDate?.toIso8601String(),
    };
  }

  factory GoalStep.fromMap(Map<String, dynamic> map) {
    // Accept both DB snake_case and model camelCase keys
    final isCompletedRaw = map['is_completed'] ?? map['isCompleted'] ?? 0;
    final completedRaw = map['completed_date'] ?? map['completedDate'];
    return GoalStep(
      id: (map['id'] ?? map['step_id']) as int,
      goalId: (map['goal_id'] ?? map['goalId']) as int,
      description: (map['description'] ?? '') as String,
      isCompleted: (isCompletedRaw is int ? isCompletedRaw == 1 : isCompletedRaw == true),
      completedDate: completedRaw is String && completedRaw.isNotEmpty ? DateTime.tryParse(completedRaw) : null,
    );
  }
}

class Goal {
  final int id;
  final String title;
  final String description;
  final GoalDuration duration;
  final DateTime startDate;
  final DateTime endDate;
  List<GoalStep> steps;
  String comments;
  double progressPercentage;

  Goal({
    required this.id,
    required this.title,
    required this.description,
    required this.duration,
    required this.startDate,
    required this.endDate,
    this.steps = const [],
    this.comments = '',
    this.progressPercentage = 0.0,
  });

  void updateProgress() {
    if (steps.isEmpty) {
      progressPercentage = 0.0;
      return;
    }
    int completedSteps = steps.where((step) => step.isCompleted).length;
    progressPercentage = (completedSteps / steps.length) * 100;
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'duration': duration.index,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'comments': comments,
      'progressPercentage': progressPercentage,
    };
  }

  factory Goal.fromMap(Map<String, dynamic> map) {
    // Accept both DB (snake_case) and in-memory (camelCase) keys
    final durationRaw = map['duration'];
    final start = map['start_date'] ?? map['startDate'];
    final end = map['end_date'] ?? map['endDate'];
    return Goal(
      id: map['id'] as int,
      title: (map['title'] ?? '') as String,
      description: (map['description'] ?? '') as String,
      duration: durationRaw is int ? GoalDuration.values[durationRaw] : GoalDuration.weekly,
      startDate: start is String ? DateTime.parse(start) : DateTime.now(),
      endDate: end is String ? DateTime.parse(end) : DateTime.now(),
      comments: (map['comments'] ?? '') as String,
      progressPercentage: toGoalDouble(map['progress_percentage'] ?? map['progressPercentage']) ?? 0.0,
      steps: <GoalStep>[], // mutable list to allow addAll later
    );
  }
}

double? toGoalDouble(dynamic value) {
  if (value == null) return null;
  if (value is double) return value;
  if (value is int) return value.toDouble();
  if (value is String) return double.tryParse(value);
  return null;
}
