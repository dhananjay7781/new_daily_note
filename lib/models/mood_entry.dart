import 'package:flutter/material.dart';

enum MoodType { veryHappy, happy, neutral, sad, verySad, angry, excited, stressed, calm, energetic }

class MoodEntry {
  final int? id;
  final MoodType mood;
  final String? note;
  final DateTime date;
  final DateTime createdAt;

  MoodEntry({
    this.id,
    required this.mood,
    this.note,
    required this.date,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'mood': mood.index,
      'note': note,
      'date': date.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory MoodEntry.fromMap(Map<String, dynamic> map) {
    return MoodEntry(
      id: map['id'],
      mood: MoodType.values[map['mood']],
      note: map['note'],
      date: DateTime.parse(map['date']),
      createdAt: DateTime.parse(map['created_at']),
    );
  }

  static String getMoodEmoji(MoodType mood) {
    switch (mood) {
      case MoodType.veryHappy:
        return '😁';
      case MoodType.happy:
        return '😊';
      case MoodType.neutral:
        return '😐';
      case MoodType.sad:
        return '😢';
      case MoodType.verySad:
        return '😭';
      case MoodType.angry:
        return '😡';
      case MoodType.excited:
        return '🤩';
      case MoodType.stressed:
        return '😰';
      case MoodType.calm:
        return '😌';
      case MoodType.energetic:
        return '⚡';
    }
  }

  static String getMoodLabel(MoodType mood) {
    switch (mood) {
      case MoodType.veryHappy:
        return 'Very Happy';
      case MoodType.happy:
        return 'Happy';
      case MoodType.neutral:
        return 'Neutral';
      case MoodType.sad:
        return 'Sad';
      case MoodType.verySad:
        return 'Very Sad';
      case MoodType.angry:
        return 'Angry';
      case MoodType.excited:
        return 'Excited';
      case MoodType.stressed:
        return 'Stressed';
      case MoodType.calm:
        return 'Calm';
      case MoodType.energetic:
        return 'Energetic';
    }
  }

  static Color getMoodColor(MoodType mood) {
    switch (mood) {
      case MoodType.veryHappy:
        return Colors.green[300]!;
      case MoodType.happy:
        return Colors.green[200]!;
      case MoodType.neutral:
        return Colors.grey[400]!;
      case MoodType.sad:
        return Colors.blue[300]!;
      case MoodType.verySad:
        return Colors.blue[500]!;
      case MoodType.angry:
        return Colors.red[400]!;
      case MoodType.excited:
        return Colors.orange[300]!;
      case MoodType.stressed:
        return Colors.red[300]!;
      case MoodType.calm:
        return Colors.teal[200]!;
      case MoodType.energetic:
        return Colors.yellow[400]!;
    }
  }
}