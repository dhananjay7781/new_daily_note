import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/goal.dart';
import '../services/cross_platform_database.dart';
import 'goals_screen.dart';

class GoalsDashboardScreen extends StatefulWidget {
  const GoalsDashboardScreen({super.key});

  @override
  State<GoalsDashboardScreen> createState() => _GoalsDashboardScreenState();
}

class _GoalsDashboardScreenState extends State<GoalsDashboardScreen> {
  final CrossPlatformDatabaseHelper _dbHelper = CrossPlatformDatabaseHelper.instance;
  List<Goal> _goals = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadGoals();
  }

  Future<void> _loadGoals() async {
    setState(() => _isLoading = true);
    final goals = await _dbHelper.getAllGoals();
    setState(() {
      _goals = goals;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final yearlyGoals = _goals.where((g) => g.duration == GoalDuration.yearly).toList();
    final monthlyGoals = _goals.where((g) => g.duration == GoalDuration.monthly).toList();
    final weeklyGoals = _goals.where((g) => g.duration == GoalDuration.weekly).toList();

    return Scaffold(
      // appBar: AppBar(
      //   title: const Text('Goals Dashboard'),
      //   actions: [
      //     IconButton(
      //       icon: const Icon(Icons.refresh),
      //       onPressed: _loadGoals,
      //     ),
      //   ],
      // ),
      body: RefreshIndicator(
        onRefresh: _loadGoals,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildOverallProgress(),
              const SizedBox(height: 24),
              _buildGoalTypeDistribution(yearlyGoals, monthlyGoals, weeklyGoals),
              const SizedBox(height: 24),
              _buildUpcomingDeadlines(),
              const SizedBox(height: 24),
              _buildHighPriorityGoals(),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const GoalsScreen()),
          ).then((_) => _loadGoals());
        },
        icon: const Icon(Icons.add),
        label: const Text('Set New Goal'),
      ),
    );
  }

  Widget _buildOverallProgress() {
    if (_goals.isEmpty) {
      return _buildEmptyCard(
        'No Goals Set',
        'Start setting your goals to track progress',
        Icons.track_changes,
      );
    }

    final completedGoals = _goals.where((g) => g.progressPercentage == 100).length;
    final inProgressGoals = _goals.where((g) => g.progressPercentage > 0 && g.progressPercentage < 100).length;
    final notStartedGoals = _goals.where((g) => g.progressPercentage == 0).length;

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Overall Progress',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatistic(
                  completedGoals,
                  'Completed',
                  Icons.check_circle,
                  Colors.green,
                ),
                _buildStatistic(
                  inProgressGoals,
                  'In Progress',
                  Icons.trending_up,
                  Colors.orange,
                ),
                _buildStatistic(
                  notStartedGoals,
                  'Not Started',
                  Icons.schedule,
                  Colors.grey,
                ),
              ],
            ),
            const SizedBox(height: 16),
            LinearProgressIndicator(
              value: completedGoals / _goals.length,
              backgroundColor: Colors.grey[200],
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.green),
              minHeight: 8,
              borderRadius: BorderRadius.circular(4),
            ),
            const SizedBox(height: 8),
            Text(
              '${(completedGoals / _goals.length * 100).toStringAsFixed(1)}% of all goals completed',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGoalTypeDistribution(
    List<Goal> yearlyGoals,
    List<Goal> monthlyGoals,
    List<Goal> weeklyGoals,
  ) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Goals by Duration',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildGoalTypeCard(
                    'Yearly',
                    yearlyGoals.length,
                    Icons.calendar_today,
                    Colors.blue,
                    yearlyGoals,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildGoalTypeCard(
                    'Monthly',
                    monthlyGoals.length,
                    Icons.calendar_month,
                    Colors.purple,
                    monthlyGoals,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildGoalTypeCard(
                    'Weekly',
                    weeklyGoals.length,
                    Icons.calendar_view_week,
                    Colors.teal,
                    weeklyGoals,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUpcomingDeadlines() {
    final now = DateTime.now();
    final upcomingGoals = _goals
        .where((g) =>
            g.progressPercentage < 100 &&
            g.endDate.isAfter(now) &&
            g.endDate.isBefore(now.add(const Duration(days: 30))))
        .toList()
      ..sort((a, b) => a.endDate.compareTo(b.endDate));

    if (upcomingGoals.isEmpty) {
      return _buildEmptyCard(
        'No Upcoming Deadlines',
        'All clear for now! Keep up the good work.',
        Icons.event_available,
      );
    }

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Upcoming Deadlines',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: upcomingGoals.take(3).length,
              itemBuilder: (context, index) {
                final goal = upcomingGoals[index];
                final daysLeft = goal.endDate.difference(now).inDays;
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: _getDeadlineColor(daysLeft),
                    child: Text(
                      daysLeft.toString(),
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                  title: Text(
                    goal.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(
                    'Due ${DateFormat('MMM d, y').format(goal.endDate)}',
                  ),
                  trailing: CircularProgressIndicator(
                    value: goal.progressPercentage / 100,
                    backgroundColor: Colors.grey[200],
                    strokeWidth: 8,
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHighPriorityGoals() {
    final inProgressGoals = _goals
        .where((g) => g.progressPercentage > 0 && g.progressPercentage < 100)
        .toList()
      ..sort((a, b) => b.progressPercentage.compareTo(a.progressPercentage));

    if (inProgressGoals.isEmpty) {
      return _buildEmptyCard(
        'No Goals in Progress',
        'Start working on your goals to see them here',
        Icons.run_circle,
      );
    }

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Goals in Progress',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: inProgressGoals.take(3).length,
              itemBuilder: (context, index) {
                final goal = inProgressGoals[index];
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    child: Icon(
                      _getGoalTypeIcon(goal.duration),
                      color: Colors.white,
                    ),
                  ),
                  title: Text(
                    goal.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: LinearProgressIndicator(
                    value: goal.progressPercentage / 100,
                    backgroundColor: Colors.grey[200],
                    valueColor: AlwaysStoppedAnimation<Color>(
                      _getProgressColor(goal.progressPercentage),
                    ),
                  ),
                  trailing: Text(
                    '${goal.progressPercentage.round()}%',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatistic(int count, String label, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 32),
        const SizedBox(height: 8),
        Text(
          count.toString(),
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: color,
              ),
        ),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }

  Widget _buildGoalTypeCard(
    String title,
    int count,
    IconData icon,
    Color color,
    List<Goal> goals,
  ) {
    final completedCount = goals.where((g) => g.progressPercentage == 100).length;
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 8),
            Text(
              count.toString(),
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
            ),
            Text(title, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 4),
            Text(
              '$completedCount completed',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.green,
                  ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyCard(String title, String subtitle, IconData icon) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(
              icon,
              size: 48,
              color: Theme.of(context).colorScheme.primary.withOpacity(0.5),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).textTheme.bodySmall?.color,
                  ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Color _getDeadlineColor(int daysLeft) {
    if (daysLeft <= 7) return Colors.red;
    if (daysLeft <= 14) return Colors.orange;
    return Colors.green;
  }

  IconData _getGoalTypeIcon(GoalDuration duration) {
    switch (duration) {
      case GoalDuration.yearly:
        return Icons.calendar_today;
      case GoalDuration.monthly:
        return Icons.calendar_month;
      case GoalDuration.weekly:
        return Icons.calendar_view_week;
    }
  }

  Color _getProgressColor(double percentage) {
    if (percentage >= 75) return Colors.green;
    if (percentage >= 50) return Colors.orange;
    return Colors.red;
  }
}
