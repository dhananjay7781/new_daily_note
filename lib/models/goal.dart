import 'package:flutter/material.dart';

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
    return GoalStep(
      id: map['id'],
      goalId: map['goalId'],
      description: map['description'],
      isCompleted: map['isCompleted'] == 1,
      completedDate: map['completedDate'] != null
          ? DateTime.parse(map['completedDate'])
          : null,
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
    return Goal(
      id: map['id'],
      title: map['title'],
      description: map['description'],
      duration: GoalDuration.values[map['duration']],
      startDate: DateTime.parse(map['startDate']),
      endDate: DateTime.parse(map['endDate']),
      comments: map['comments'],
      progressPercentage: map['progressPercentage'],
    );
  }
}
