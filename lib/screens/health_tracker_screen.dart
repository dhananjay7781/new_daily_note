import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:health/health.dart';
import 'package:pedometer/pedometer.dart';
import '../models/weight_entry.dart';
import '../models/meal_entry.dart';
import '../models/step_entry.dart';
import '../models/health_goal.dart';
import '../services/cross_platform_database.dart';
import 'weight_tracker_screen.dart';
import 'meal_tracker_screen.dart';
import 'steps_tracker_screen.dart';

class HealthTrackerScreen extends StatefulWidget {
  const HealthTrackerScreen({super.key});

  @override
  State<HealthTrackerScreen> createState() => _HealthTrackerScreenState();
}

class _HealthTrackerScreenState extends State<HealthTrackerScreen>
    with SingleTickerProviderStateMixin {
  final CrossPlatformDatabaseHelper _dbHelper =
      CrossPlatformDatabaseHelper.instance;

  WeightEntry? _latestWeight;
  HealthGoal? _healthGoal;
  int _todaySteps = 0;
  double _todayCalories = 0.0;
  bool _isLoading = true;
  bool _healthPermissionsGranted = false;

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  StreamSubscription<StepCount>? _stepCountSubscription;

  // Health plugin
  final Health _health = Health();

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );

    _loadData();
    _initializeHealthTracking();
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _stepCountSubscription?.cancel();
    super.dispose();
  }

  Future<void> _initializeHealthTracking() async {
    // Request health permissions
    if (Platform.isIOS || Platform.isAndroid) {
      final types = [
        HealthDataType.STEPS,
        HealthDataType.ACTIVE_ENERGY_BURNED,
        HealthDataType.WEIGHT,
      ];

      try {
        _healthPermissionsGranted = await _health.requestAuthorization(types);
        if (_healthPermissionsGranted) {
          await _syncHealthData();
        }
      } catch (e) {
        debugPrint('Error requesting health permissions: $e');
      }
    }

    // Start pedometer for real-time step counting
    _startPedometer();
  }

  void _startPedometer() {
    try {
      _stepCountSubscription = Pedometer.stepCountStream.listen(
        (StepCount event) {
          setState(() {
            _todaySteps = event.steps;
          });
          _saveStepsToDatabase();
        },
        onError: (error) {
          // Silently handle pedometer errors (common on simulator)
          // Only log in debug mode without printing to console
          if (error.toString().contains('Step Count is not available')) {
            // Running on simulator or device without pedometer support
            // Use mock data or database values instead
          }
        },
      );
    } catch (e) {
      // Silently catch pedometer initialization errors
    }
  }

  Future<void> _syncHealthData() async {
    if (!_healthPermissionsGranted) return;

    final now = DateTime.now();
    final midnight = DateTime(now.year, now.month, now.day);

    try {
      // Get steps from Health app
      final steps = await _health.getTotalStepsInInterval(midnight, now);
      if (steps != null) {
        setState(() {
          _todaySteps = steps;
        });
        await _saveStepsToDatabase();
      }
    } catch (e) {
      debugPrint('Error syncing health data: $e');
    }
  }

  Future<void> _saveStepsToDatabase() async {
    final today = DateTime.now();
    final existingEntry = await _dbHelper.getStepEntryByDate(today);

    if (existingEntry != null) {
      await _dbHelper.updateStepEntry(
        existingEntry.copyWith(steps: _todaySteps),
      );
    } else {
      await _dbHelper.insertStepEntry(
        StepEntry(steps: _todaySteps, date: today),
      );
    }
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final weight = await _dbHelper.getLatestWeightEntry();
      final goal = await _dbHelper.getHealthGoal();
      final calories = await _dbHelper.getTotalCaloriesByDate(DateTime.now());
      final stepEntry = await _dbHelper.getStepEntryByDate(DateTime.now());

      setState(() {
        _latestWeight = weight;
        _healthGoal = goal;
        _todayCalories = calories;
        if (stepEntry != null) {
          _todaySteps = stepEntry.steps;
        }
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading data: $e')),
        );
      }
    }
  }

  double get _stepsProgress {
    if (_healthGoal == null) return 0.0;
    return (_todaySteps / _healthGoal!.dailyStepsGoal).clamp(0.0, 1.0);
  }

  double get _caloriesProgress {
    if (_healthGoal == null) return 0.0;
    return (_todayCalories / _healthGoal!.dailyCaloriesGoal).clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Health Tracker',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.pink, Colors.purple],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: 'Health Goals',
            onPressed: () => _showGoalsDialog(),
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.pink.withOpacity(0.05),
              Colors.purple.withOpacity(0.05),
            ],
          ),
        ),
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : RefreshIndicator(
                onRefresh: () async {
                  await _syncHealthData();
                  await _loadData();
                },
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildBMICard(),
                      const SizedBox(height: 20),
                      _buildDailyGoalsCard(),
                      const SizedBox(height: 20),
                      _buildQuickActionsGrid(),
                      const SizedBox(height: 20),
                      _buildTodayStats(),
                    ],
                  ),
                ),
              ),
      ),
    );
  }

  Widget _buildBMICard() {
    final bmi = _latestWeight?.bmi;
    final bmiCategory = _latestWeight?.bmiCategory ?? 'Unknown';
    final weight = _latestWeight?.weight;

    Color bmiColor = Colors.grey;
    if (bmi != null) {
      if (bmi < 18.5) {
        bmiColor = Colors.blue;
      } else if (bmi < 25) {
        bmiColor = Colors.green;
      } else if (bmi < 30) {
        bmiColor = Colors.orange;
      } else {
        bmiColor = Colors.red;
      }
    }

    return FadeTransition(
      opacity: _fadeAnimation,
      child: Card(
        elevation: 12,
        shadowColor: Colors.pink.withOpacity(0.4),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: LinearGradient(
              colors: [
                Colors.pink.withOpacity(0.1),
                Colors.purple.withOpacity(0.1),
              ],
            ),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Colors.pink, Colors.purple],
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Icon(
                      Icons.monitor_weight,
                      color: Colors.white,
                      size: 32,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Body Mass Index',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          bmi != null ? bmiCategory : 'No data',
                          style: TextStyle(
                            color: bmiColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (bmi != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: bmiColor.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: bmiColor, width: 2),
                      ),
                      child: Text(
                        bmi.toStringAsFixed(1),
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: bmiColor,
                        ),
                      ),
                    ),
                ],
              ),
              if (weight != null) ...[
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildBMIInfoItem(
                      'Weight',
                      '${weight.toStringAsFixed(1)} kg',
                      Icons.fitness_center,
                      Colors.pink,
                    ),
                    if (_latestWeight?.height != null)
                      _buildBMIInfoItem(
                        'Height',
                        '${_latestWeight!.height!.toStringAsFixed(0)} cm',
                        Icons.height,
                        Colors.purple,
                      ),
                    if (_healthGoal?.targetWeight != null)
                      _buildBMIInfoItem(
                        'Target',
                        '${_healthGoal!.targetWeight!.toStringAsFixed(1)} kg',
                        Icons.flag,
                        Colors.orange,
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBMIInfoItem(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            color: Colors.grey[600],
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildDailyGoalsCard() {
    return TweenAnimationBuilder<double>(
      duration: const Duration(milliseconds: 800),
      tween: Tween(begin: 0.0, end: 1.0),
      builder: (context, value, child) {
        return Transform.scale(
          scale: value,
          child: Opacity(opacity: value, child: child),
        );
      },
      child: Card(
        elevation: 12,
        shadowColor: Colors.purple.withOpacity(0.4),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Container(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.track_changes, color: Colors.purple, size: 28),
                  SizedBox(width: 12),
                  Text(
                    'Daily Goals',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              _buildProgressRing(
                'Steps',
                _todaySteps.toString(),
                _healthGoal?.dailyStepsGoal.toString() ?? '10000',
                _stepsProgress,
                Colors.blue,
                Icons.directions_walk,
              ),
              const SizedBox(height: 20),
              _buildProgressRing(
                'Calories',
                _todayCalories.toStringAsFixed(0),
                _healthGoal?.dailyCaloriesGoal.toStringAsFixed(0) ?? '2000',
                _caloriesProgress,
                Colors.orange,
                Icons.local_fire_department,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProgressRing(
    String label,
    String current,
    String goal,
    double progress,
    Color color,
    IconData icon,
  ) {
    return Row(
      children: [
        SizedBox(
          width: 80,
          height: 80,
          child: Stack(
            children: [
              SizedBox(
                width: 80,
                height: 80,
                child: CircularProgressIndicator(
                  value: progress,
                  strokeWidth: 8,
                  backgroundColor: color.withOpacity(0.2),
                  valueColor: AlwaysStoppedAnimation<Color>(color),
                ),
              ),
              Center(
                child: Icon(icon, color: color, size: 32),
              ),
            ],
          ),
        ),
        const SizedBox(width: 20),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '$current / $goal',
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: progress,
                  backgroundColor: color.withOpacity(0.2),
                  valueColor: AlwaysStoppedAnimation<Color>(color),
                  minHeight: 6,
                ),
              ),
            ],
          ),
        ),
        Text(
          '${(progress * 100).toStringAsFixed(0)}%',
          style: TextStyle(
            color: color,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildQuickActionsGrid() {
    return TweenAnimationBuilder<double>(
      duration: const Duration(milliseconds: 1000),
      tween: Tween(begin: 0.0, end: 1.0),
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0, 50 * (1 - value)),
          child: Opacity(opacity: value, child: child),
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Quick Actions',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            mainAxisSpacing: 16,
            crossAxisSpacing: 16,
            childAspectRatio: 1.2,
            children: [
              _buildQuickActionCard(
                'Weight',
                Icons.monitor_weight,
                const LinearGradient(colors: [Colors.pink, Colors.red]),
                () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const WeightTrackerScreen(),
                  ),
                ).then((_) => _loadData()),
              ),
              _buildQuickActionCard(
                'Meals',
                Icons.restaurant,
                const LinearGradient(colors: [Colors.orange, Colors.deepOrange]),
                () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const MealTrackerScreen(),
                  ),
                ).then((_) => _loadData()),
              ),
              _buildQuickActionCard(
                'Steps',
                Icons.directions_walk,
                const LinearGradient(colors: [Colors.blue, Colors.cyan]),
                () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const StepsTrackerScreen(),
                  ),
                ).then((_) => _loadData()),
              ),
              _buildQuickActionCard(
                'Goals',
                Icons.flag,
                const LinearGradient(colors: [Colors.purple, Colors.deepPurple]),
                () => _showGoalsDialog(),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionCard(
    String title,
    IconData icon,
    Gradient gradient,
    VoidCallback onTap,
  ) {
    return Card(
      elevation: 8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          decoration: BoxDecoration(
            gradient: gradient,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: Colors.white, size: 48),
              const SizedBox(height: 12),
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTodayStats() {
    return TweenAnimationBuilder<double>(
      duration: const Duration(milliseconds: 1200),
      tween: Tween(begin: 0.0, end: 1.0),
      builder: (context, value, child) {
        return Opacity(opacity: value, child: child);
      },
      child: Card(
        elevation: 8,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.today, color: Colors.pink, size: 24),
                  SizedBox(width: 12),
                  Text(
                    'Today\'s Summary',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildStatItem(
                    Icons.directions_walk,
                    _todaySteps.toString(),
                    'Steps',
                    Colors.blue,
                  ),
                  Container(
                    width: 1,
                    height: 50,
                    color: Colors.grey[300],
                  ),
                  _buildStatItem(
                    Icons.local_fire_department,
                    _todayCalories.toStringAsFixed(0),
                    'Calories',
                    Colors.orange,
                  ),
                  Container(
                    width: 1,
                    height: 50,
                    color: Colors.grey[300],
                  ),
                  _buildStatItem(
                    Icons.fitness_center,
                    _latestWeight?.weight.toStringAsFixed(1) ?? '--',
                    'Weight (kg)',
                    Colors.pink,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatItem(
    IconData icon,
    String value,
    String label,
    Color color,
  ) {
    return Column(
      children: [
        Icon(icon, color: color, size: 32),
        const SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  Future<void> _showGoalsDialog() async {
    final goal = _healthGoal ?? HealthGoal();
    
    final stepsController = TextEditingController(
      text: goal.dailyStepsGoal.toString(),
    );
    final caloriesController = TextEditingController(
      text: goal.dailyCaloriesGoal.toStringAsFixed(0),
    );
    final targetWeightController = TextEditingController(
      text: goal.targetWeight?.toStringAsFixed(1) ?? '',
    );

    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.track_changes, color: Colors.purple),
            SizedBox(width: 12),
            Text('Set Health Goals'),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: stepsController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Daily Steps Goal',
                  prefixIcon: const Icon(Icons.directions_walk),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: caloriesController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Daily Calories Goal',
                  prefixIcon: const Icon(Icons.local_fire_department),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: targetWeightController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Target Weight (kg)',
                  prefixIcon: const Icon(Icons.flag),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context, {
                'steps': int.tryParse(stepsController.text) ?? 10000,
                'calories': double.tryParse(caloriesController.text) ?? 2000,
                'targetWeight': targetWeightController.text.isEmpty
                    ? null
                    : double.tryParse(targetWeightController.text),
              });
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.purple,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (result != null) {
      final updatedGoal = goal.copyWith(
        dailyStepsGoal: result['steps'],
        dailyCaloriesGoal: result['calories'],
        targetWeight: result['targetWeight'],
        updatedAt: DateTime.now(),
      );

      if (goal.id == null) {
        await _dbHelper.insertHealthGoal(updatedGoal);
      } else {
        await _dbHelper.updateHealthGoal(updatedGoal);
      }

      _loadData();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Health goals updated!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    }
  }
}
