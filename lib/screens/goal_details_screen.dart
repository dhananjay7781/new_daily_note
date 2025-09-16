import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/goal.dart';
import '../services/cross_platform_database.dart';

class GoalDetailsScreen extends StatefulWidget {
  final Goal goal;

  const GoalDetailsScreen({
    super.key,
    required this.goal,
  });

  @override
  State<GoalDetailsScreen> createState() => _GoalDetailsScreenState();
}

class _GoalDetailsScreenState extends State<GoalDetailsScreen> {
  final CrossPlatformDatabaseHelper _dbHelper = CrossPlatformDatabaseHelper.instance;
  late TextEditingController _commentsController;
  late List<GoalStep> _steps;

  @override
  void initState() {
    super.initState();
    _commentsController = TextEditingController(text: widget.goal.comments);
    _steps = List.from(widget.goal.steps);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Goal Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () => _confirmDelete(),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            const SizedBox(height: 24),
            _buildProgress(),
            const SizedBox(height: 24),
            _buildSteps(),
            const SizedBox(height: 24),
            _buildComments(),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddStepDialog,
        child: const Icon(Icons.add_task),
      ),
    );
  }

  Widget _buildHeader() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.goal.title,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              widget.goal.description,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Icon(
                  Icons.calendar_today,
                  size: 16,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  '${DateFormat('MMM d, y').format(widget.goal.startDate)} - '
                  '${DateFormat('MMM d, y').format(widget.goal.endDate)}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProgress() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Progress',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            LinearProgressIndicator(
              value: widget.goal.progressPercentage / 100,
              minHeight: 10,
              backgroundColor: Colors.grey[200],
            ),
            const SizedBox(height: 8),
            Text(
              '${widget.goal.progressPercentage.toStringAsFixed(1)}% Complete',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSteps() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Steps to Achieve',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            if (_steps.isEmpty)
              const Center(
                child: Text('No steps added yet. Tap + to add steps.'),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _steps.length,
                itemBuilder: (context, index) {
                  final step = _steps[index];
                  return CheckboxListTile(
                    value: step.isCompleted,
                    onChanged: (value) async {
                      setState(() {
                        final updatedStep = GoalStep(
                          id: step.id,
                          goalId: step.goalId,
                          description: step.description,
                          isCompleted: value ?? false,
                          completedDate: value == true ? DateTime.now() : null,
                        );
                        final newSteps = List<GoalStep>.from(_steps);
                        newSteps[index] = updatedStep;
                        _steps = newSteps;
                        widget.goal.steps = List.from(newSteps);
                        widget.goal.updateProgress();
                      });
                      await _dbHelper.updateGoal(widget.goal);
                    },
                    title: Text(step.description),
                    subtitle: step.completedDate != null
                        ? Text(
                            'Completed on ${DateFormat('MMM d, y').format(step.completedDate!)}')
                        : null,
                    secondary: IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => _deleteStep(index),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildComments() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Comments',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _commentsController,
              maxLines: 5,
              decoration: const InputDecoration(
                hintText: 'Add your comments here...',
                border: OutlineInputBorder(),
              ),
              onChanged: (value) async {
                widget.goal.comments = value;
                await _dbHelper.updateGoal(widget.goal);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showAddStepDialog() async {
    final TextEditingController stepController = TextEditingController();

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Step'),
        content: TextField(
          controller: stepController,
          decoration: const InputDecoration(
            labelText: 'Step Description',
            hintText: 'What needs to be done?',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              if (stepController.text.isEmpty) return;
              final step = GoalStep(
                id: DateTime.now().millisecondsSinceEpoch,
                goalId: widget.goal.id,
                description: stepController.text,
              );
              setState(() {
                _steps = [..._steps, step];
                widget.goal.steps = [...widget.goal.steps, step];
                widget.goal.updateProgress();
              });
              await _dbHelper.updateGoal(widget.goal);
              if (mounted) Navigator.pop(context);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteStep(int index) async {
    setState(() {
      _steps = List.from(_steps)..removeAt(index);
      widget.goal.steps = List.from(widget.goal.steps)..removeAt(index);
      widget.goal.updateProgress();
    });
    await _dbHelper.updateGoal(widget.goal);
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Goal'),
        content: const Text('Are you sure you want to delete this goal?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _dbHelper.deleteGoal(widget.goal.id);
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  void dispose() {
    _commentsController.dispose();
    super.dispose();
  }
}
