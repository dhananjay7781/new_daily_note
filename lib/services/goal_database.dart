import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import '../models/goal.dart';

/// This mixin provides goal-related database operations
mixin GoalDatabaseMethods on Object {
  // These methods should be implemented by the class using this mixin
  Future<Database> get database;
  List<Goal> get goals;
  set goals(List<Goal> value);
  Future<void> saveToWebStorage();
  Future<List<Goal>> getAllGoals() async {
    if (kIsWeb) {
      return goals;
    }
    final db = await database;
    final List<Map<String, dynamic>> goalMaps = await db.query('goals');
    
    return Future.wait(goalMaps.map((goalMap) async {
      final List<Map<String, dynamic>> stepMaps = await db.query(
        'goal_steps',
        where: 'goal_id = ?',
        whereArgs: [goalMap['id']],
      );
      
      final steps = stepMaps.map((stepMap) => GoalStep.fromMap(stepMap)).toList();
      final goal = Goal.fromMap(goalMap);
      goal.steps.addAll(steps);
      goal.updateProgress();
      return goal;
    }).toList());
  }

  Future<void> insertGoal(Goal goal) async {
    if (kIsWeb) {
      goals = [...goals, goal];
      await saveToWebStorage();
      return;
    }
    final db = await database;
    await db.transaction((txn) async {
      await txn.insert('goals', goal.toMap());
      for (final step in goal.steps) {
        await txn.insert('goal_steps', step.toMap());
      }
    });
  }

  Future<void> updateGoal(Goal goal) async {
    if (kIsWeb) {
      final allGoals = goals;
      final index = allGoals.indexWhere((g) => g.id == goal.id);
      if (index != -1) {
        allGoals[index] = goal;
        goals = allGoals;
        await saveToWebStorage();
      }
      return;
    }
    final db = await database;
    await db.transaction((txn) async {
      await txn.update(
        'goals',
        goal.toMap(),
        where: 'id = ?',
        whereArgs: [goal.id],
      );
      
      // Delete all existing steps
      await txn.delete(
        'goal_steps',
        where: 'goal_id = ?',
        whereArgs: [goal.id],
      );
      
      // Insert updated steps
      for (final step in goal.steps) {
        await txn.insert('goal_steps', step.toMap());
      }
    });
  }

  Future<void> deleteGoal(int id) async {
    if (kIsWeb) {
      goals = goals.where((goal) => goal.id != id).toList();
      await saveToWebStorage();
      return;
    }
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete(
        'goal_steps',
        where: 'goal_id = ?',
        whereArgs: [id],
      );
      await txn.delete(
        'goals',
        where: 'id = ?',
        whereArgs: [id],
      );
    });
  }
}
