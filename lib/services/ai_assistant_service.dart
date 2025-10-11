import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/goal.dart';

class AIAssistantService {
  static const String _baseUrl = 'https://api.openai.com/v1/chat/completions';
  static const String _apiKey = 'YOUR_OPENAI_API_KEY'; // Replace with your actual API key
  
  // Fallback AI service using a local/mock implementation
  static const bool _useLocalAI = true; // Set to false when you have OpenAI API key

  static Future<List<String>> generateGoalSteps({
    required String goalTitle,
    required String goalDescription,
    required GoalDuration duration,
    int maxSteps = 8,
  }) async {
    if (_useLocalAI) {
      return _generateLocalSteps(goalTitle, goalDescription, duration, maxSteps);
    }
    
    try {
      final response = await _callOpenAI(goalTitle, goalDescription, duration, maxSteps);
      if (response != null) {
        return response;
      }
    } catch (e) {
      print('AI API error: $e');
    }
    
    // Fallback to local generation
    return _generateLocalSteps(goalTitle, goalDescription, duration, maxSteps);
  }

  static Future<List<String>?> _callOpenAI(
    String goalTitle,
    String goalDescription,
    GoalDuration duration,
    int maxSteps,
  ) async {
    if (_apiKey == 'YOUR_OPENAI_API_KEY') {
      return null; // No API key configured
    }

    final prompt = _buildPrompt(goalTitle, goalDescription, duration, maxSteps);
    
    final headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $_apiKey',
    };

    final body = json.encode({
      'model': 'gpt-3.5-turbo',
      'messages': [
        {
          'role': 'system',
          'content': 'You are a productivity assistant that helps break down goals into actionable steps.'
        },
        {
          'role': 'user',
          'content': prompt,
        }
      ],
      'max_tokens': 500,
      'temperature': 0.7,
    });

    final response = await http.post(
      Uri.parse(_baseUrl),
      headers: headers,
      body: body,
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final content = data['choices'][0]['message']['content'] as String;
      return _parseStepsFromResponse(content);
    } else {
      throw Exception('Failed to generate steps: ${response.statusCode}');
    }
  }

  static String _buildPrompt(
    String goalTitle,
    String goalDescription,
    GoalDuration duration,
    int maxSteps,
  ) {
    final timeframe = _getDurationString(duration);
    
    return '''
Break down this $timeframe goal into $maxSteps or fewer actionable steps:

Goal: $goalTitle
Description: $goalDescription

Please provide a numbered list of specific, actionable steps that can help achieve this goal within the $timeframe timeframe. Each step should be:
- Specific and actionable
- Measurable when possible
- Realistic and achievable
- Time-bound when appropriate

Format your response as a simple numbered list, one step per line.
''';
  }

  static String _getDurationString(GoalDuration duration) {
    switch (duration) {
      case GoalDuration.weekly:
        return 'weekly';
      case GoalDuration.monthly:
        return 'monthly';
      case GoalDuration.yearly:
        return 'yearly';
    }
  }

  static List<String> _parseStepsFromResponse(String response) {
    final lines = response.split('\n');
    final steps = <String>[];
    
    for (String line in lines) {
      line = line.trim();
      if (line.isEmpty) continue;
      
      // Remove numbering (1., 2., etc.) and clean up
      final cleanLine = line.replaceFirst(RegExp(r'^\d+\.?\s*'), '').trim();
      if (cleanLine.isNotEmpty && cleanLine.length > 3) {
        steps.add(cleanLine);
      }
    }
    
    return steps;
  }

  // Local AI implementation using predefined patterns
  static List<String> _generateLocalSteps(
    String goalTitle,
    String goalDescription,
    GoalDuration duration,
    int maxSteps,
  ) {
    final steps = <String>[];
    final lowerTitle = goalTitle.toLowerCase();
    final lowerDesc = goalDescription.toLowerCase();
    
    // Health & Fitness goals
    if (_containsAny(lowerTitle + ' ' + lowerDesc, 
        ['fitness', 'exercise', 'workout', 'health', 'weight', 'gym', 'run', 'walk'])) {
      steps.addAll(_getHealthSteps(duration));
    }
    // Learning goals
    else if (_containsAny(lowerTitle + ' ' + lowerDesc, 
        ['learn', 'study', 'course', 'skill', 'language', 'read', 'book'])) {
      steps.addAll(_getLearningSteps(duration));
    }
    // Career goals
    else if (_containsAny(lowerTitle + ' ' + lowerDesc, 
        ['career', 'job', 'work', 'promotion', 'project', 'business'])) {
      steps.addAll(_getCareerSteps(duration));
    }
    // Financial goals
    else if (_containsAny(lowerTitle + ' ' + lowerDesc, 
        ['money', 'save', 'budget', 'invest', 'financial', 'income'])) {
      steps.addAll(_getFinancialSteps(duration));
    }
    // Creative goals
    else if (_containsAny(lowerTitle + ' ' + lowerDesc, 
        ['create', 'write', 'art', 'music', 'design', 'blog', 'video'])) {
      steps.addAll(_getCreativeSteps(duration));
    }
    // Generic goals
    else {
      steps.addAll(_getGenericSteps(duration));
    }
    
    // Customize steps based on goal specifics
    final customizedSteps = steps.take(maxSteps).map((step) {
      return step
          .replaceAll('[GOAL]', goalTitle)
          .replaceAll('[DURATION]', _getDurationString(duration));
    }).toList();
    
    return customizedSteps;
  }

  static bool _containsAny(String text, List<String> keywords) {
    return keywords.any((keyword) => text.contains(keyword));
  }

  static List<String> _getHealthSteps(GoalDuration duration) {
    switch (duration) {
      case GoalDuration.weekly:
        return [
          'Plan workout schedule for the week',
          'Prepare healthy meals and snacks',
          'Set daily activity reminders',
          'Track progress daily',
          'Schedule rest and recovery time',
        ];
      case GoalDuration.monthly:
        return [
          'Create a comprehensive fitness plan',
          'Set up nutrition tracking system',
          'Join a gym or fitness community',
          'Schedule regular health check-ins',
          'Plan reward milestones',
          'Research and try new activities',
          'Build healthy habits gradually',
        ];
      case GoalDuration.yearly:
        return [
          'Consult with healthcare professionals',
          'Set quarterly fitness assessments',
          'Create seasonal workout variations',
          'Build a support network',
          'Invest in quality equipment or memberships',
          'Learn about nutrition and recovery',
          'Track long-term progress metrics',
          'Plan for obstacles and setbacks',
        ];
    }
  }

  static List<String> _getLearningSteps(GoalDuration duration) {
    switch (duration) {
      case GoalDuration.weekly:
        return [
          'Identify specific learning resources',
          'Set daily study time blocks',
          'Create practice exercises',
          'Find study partners or groups',
          'Track learning progress',
        ];
      case GoalDuration.monthly:
        return [
          'Enroll in relevant courses or programs',
          'Create a structured learning schedule',
          'Set up practice projects',
          'Join learning communities',
          'Schedule regular assessments',
          'Find a mentor or tutor',
          'Create learning materials and notes',
        ];
      case GoalDuration.yearly:
        return [
          'Research comprehensive learning paths',
          'Set quarterly learning milestones',
          'Build a portfolio of projects',
          'Network with experts in the field',
          'Attend conferences or workshops',
          'Create teaching or sharing opportunities',
          'Plan for certification or credentials',
          'Establish long-term practice routines',
        ];
    }
  }

  static List<String> _getCareerSteps(GoalDuration duration) {
    switch (duration) {
      case GoalDuration.weekly:
        return [
          'Update resume and portfolio',
          'Network with industry contacts',
          'Complete high-impact projects',
          'Seek feedback from supervisors',
          'Research advancement opportunities',
        ];
      case GoalDuration.monthly:
        return [
          'Develop new professional skills',
          'Attend industry events and meetups',
          'Schedule informational interviews',
          'Create a personal brand strategy',
          'Set performance improvement goals',
          'Build strategic partnerships',
          'Document achievements and wins',
        ];
      case GoalDuration.yearly:
        return [
          'Create a comprehensive career plan',
          'Pursue additional certifications',
          'Build a strong professional network',
          'Seek mentorship opportunities',
          'Take on leadership responsibilities',
          'Develop expertise in key areas',
          'Create multiple income streams',
          'Plan for market changes and trends',
        ];
    }
  }

  static List<String> _getFinancialSteps(GoalDuration duration) {
    switch (duration) {
      case GoalDuration.weekly:
        return [
          'Track all expenses and income',
          'Create a weekly budget plan',
          'Identify unnecessary expenses',
          'Set up automatic savings',
          'Review financial goals progress',
        ];
      case GoalDuration.monthly:
        return [
          'Create a comprehensive budget',
          'Set up emergency fund contributions',
          'Research investment opportunities',
          'Negotiate better rates on services',
          'Track net worth changes',
          'Plan for upcoming expenses',
          'Review and optimize spending',
        ];
      case GoalDuration.yearly:
        return [
          'Create a long-term financial plan',
          'Diversify investment portfolio',
          'Build multiple income streams',
          'Plan for major life expenses',
          'Optimize tax strategies',
          'Build professional financial network',
          'Create financial safety nets',
          'Plan for retirement and future goals',
        ];
    }
  }

  static List<String> _getCreativeSteps(GoalDuration duration) {
    switch (duration) {
      case GoalDuration.weekly:
        return [
          'Set daily creative practice time',
          'Gather inspiration and references',
          'Complete small creative projects',
          'Share work for feedback',
          'Experiment with new techniques',
        ];
      case GoalDuration.monthly:
        return [
          'Plan a significant creative project',
          'Join creative communities',
          'Learn new tools and techniques',
          'Create a portfolio or showcase',
          'Collaborate with other creators',
          'Set up regular feedback sessions',
          'Document creative process',
        ];
      case GoalDuration.yearly:
        return [
          'Develop a unique creative style',
          'Build a professional portfolio',
          'Create multiple significant works',
          'Establish creative partnerships',
          'Learn business aspects of creativity',
          'Build an audience or following',
          'Plan creative career progression',
          'Explore different creative mediums',
        ];
    }
  }

  static List<String> _getGenericSteps(GoalDuration duration) {
    switch (duration) {
      case GoalDuration.weekly:
        return [
          'Break down [GOAL] into daily tasks',
          'Set up tracking and measurement system',
          'Identify required resources and tools',
          'Create accountability checkpoints',
          'Plan for potential obstacles',
        ];
      case GoalDuration.monthly:
        return [
          'Create a detailed action plan for [GOAL]',
          'Set weekly milestones and checkpoints',
          'Gather all necessary resources',
          'Find mentors or experts for guidance',
          'Build supporting habits and routines',
          'Create progress tracking system',
          'Plan celebration milestones',
        ];
      case GoalDuration.yearly:
        return [
          'Conduct thorough research on [GOAL]',
          'Create quarterly milestone plan',
          'Build a support network',
          'Develop necessary skills and knowledge',
          'Create multiple approaches and backup plans',
          'Establish long-term tracking systems',
          'Plan for scaling and growth',
          'Build sustainable practices',
        ];
    }
  }
}