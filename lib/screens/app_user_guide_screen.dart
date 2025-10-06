import 'package:flutter/material.dart';
import 'add_note_screen.dart';
import 'goals_screen.dart';
import 'category_management_screen.dart';
import 'main_dashboard.dart';

class AppUserGuideScreen extends StatefulWidget {
  const AppUserGuideScreen({super.key});

  @override
  State<AppUserGuideScreen> createState() => _AppUserGuideScreenState();
}

class _AppUserGuideScreenState extends State<AppUserGuideScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;
  
  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Icon(
              Icons.help_outline,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(width: 12),
            const Text('App User Guide'),
          ],
        ),
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          indicatorColor: Theme.of(context).colorScheme.primary,
          labelColor: Theme.of(context).colorScheme.primary,
          unselectedLabelColor: Colors.grey,
          tabs: const [
            Tab(icon: Icon(Icons.note_add), text: 'Notes'),
            Tab(icon: Icon(Icons.emoji_events), text: 'Goals'),
            Tab(icon: Icon(Icons.category), text: 'Categories'),
            Tab(icon: Icon(Icons.dashboard), text: 'Dashboard'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildNotesGuide(),
          _buildGoalsGuide(),
          _buildCategoriesGuide(),
          _buildDashboardGuide(),
        ],
      ),
      floatingActionButton: _buildQuickActionFAB(),
    );
  }

  Widget _buildNotesGuide() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildGuideHeader(
            'Managing Your Notes',
            'Learn how to create, organize, and manage your daily notes effectively.',
            Icons.note_add,
            Colors.blue,
          ),
          const SizedBox(height: 24),
          
          _buildGuideSection(
            'Creating a New Note',
            [
              _buildStep('1', 'Tap the floating "+" button on the home screen', Icons.add_circle),
              _buildStep('2', 'Enter your note title and content', Icons.edit_note),
              _buildStep('3', 'Select a category for organization', Icons.category),
              _buildStep('4', 'Choose note status (New, In Progress, Completed)', Icons.check_circle),
              _buildStep('5', 'Tap "Save" to store your note', Icons.save),
            ],
          ),
          
          _buildGuideSection(
            'Note Features',
            [
              _buildFeature('Categories', 'Organize notes by topics or projects', Icons.folder, Colors.orange),
              _buildFeature('Status Tracking', 'Track progress with status updates', Icons.timeline, Colors.green),
              _buildFeature('Search', 'Find notes quickly using search function', Icons.search, Colors.purple),
              _buildFeature('Edit & Delete', 'Modify or remove notes as needed', Icons.edit, Colors.red),
            ],
          ),
          
          _buildGuideSection(
            'Pro Tips for Note Taking',
            [
              _buildTipCard('Be Specific', 'Write clear, actionable titles for better organization', Icons.lightbulb, Colors.amber),
              _buildTipCard('Use Categories', 'Assign relevant categories to find notes quickly', Icons.folder, Colors.orange),
              _buildTipCard('Regular Updates', 'Update note status as you progress through tasks', Icons.update, Colors.blue),
            ],
          ),

          _buildActionButton(
            'Try Creating a Note',
            Icons.add,
            Colors.blue,
            () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => AddNoteScreen(selectedDate: DateTime.now())),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGoalsGuide() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildGuideHeader(
            'Setting & Achieving Goals',
            'Set meaningful goals and track your progress with actionable steps.',
            Icons.emoji_events,
            Colors.amber,
          ),
          const SizedBox(height: 24),
          
          _buildGuideSection(
            'Creating Your First Goal',
            [
              _buildStep('1', 'Navigate to Goals from the drawer menu', Icons.list_alt),
              _buildStep('2', 'Choose goal duration: Weekly, Monthly, or Yearly', Icons.calendar_today),
              _buildStep('3', 'Tap the "Add Goal" floating button', Icons.add_circle),
              _buildStep('4', 'Enter goal title and detailed description', Icons.edit),
              _buildStep('5', 'Set start and end dates for your goal', Icons.date_range),
              _buildStep('6', 'Save your goal and start adding steps', Icons.checklist),
            ],
          ),
          
          _buildGuideSection(
            'Managing Goal Steps',
            [
              _buildStep('1', 'Tap on any goal to view details', Icons.visibility),
              _buildStep('2', 'Add specific, actionable steps', Icons.add_task),
              _buildStep('3', 'Mark steps complete as you progress', Icons.check_box),
              _buildStep('4', 'Watch your progress percentage update', Icons.trending_up),
              _buildStep('5', 'Add comments and notes to track journey', Icons.comment),
            ],
          ),
          
          _buildGuideSection(
            'Goal Types & Duration',
            [
              _buildFeature('Weekly Goals', 'Short-term objectives (7 days)', Icons.calendar_view_week, Colors.green),
              _buildFeature('Monthly Goals', 'Medium-term targets (30 days)', Icons.calendar_month, Colors.blue),
              _buildFeature('Yearly Goals', 'Long-term aspirations (365 days)', Icons.calendar_today, Colors.purple),
            ],
          ),
          
          _buildGuideSection(
            'Goal Achievement Tips',
            [
              _buildTipCard('SMART Goals', 'Make goals Specific, Measurable, Achievable, Relevant, Time-bound', Icons.track_changes, Colors.green),
              _buildTipCard('Break It Down', 'Divide large goals into smaller, actionable steps', Icons.list, Colors.blue),
              _buildTipCard('Track Progress', 'Regularly update your progress and celebrate milestones', Icons.trending_up, Colors.purple),
            ],
          ),

          _buildActionButton(
            'Start Setting Goals',
            Icons.emoji_events,
            Colors.amber,
            () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const GoalsScreen()),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoriesGuide() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildGuideHeader(
            'Organizing with Categories',
            'Create and manage categories to keep your notes well-organized.',
            Icons.category,
            Colors.teal,
          ),
          const SizedBox(height: 24),
          
          _buildGuideSection(
            'Creating Categories',
            [
              _buildStep('1', 'Go to "Manage Categories" from drawer', Icons.category),
              _buildStep('2', 'Tap the "+" button to add new category', Icons.add),
              _buildStep('3', 'Enter category name and description', Icons.edit),
              _buildStep('4', 'Choose a color for visual identification', Icons.color_lens),
              _buildStep('5', 'Save to start using in your notes', Icons.save),
            ],
          ),
          
          _buildGuideSection(
            'Category Benefits',
            [
              _buildFeature('Organization', 'Group related notes together', Icons.folder_open, Colors.orange),
              _buildFeature('Quick Access', 'Filter notes by category easily', Icons.filter_list, Colors.blue),
              _buildFeature('Visual Coding', 'Color-coded for instant recognition', Icons.palette, Colors.purple),
              _buildFeature('Custom Labels', 'Create categories for any topic', Icons.label, Colors.green),
            ],
          ),
          
          _buildGuideSection(
            'Suggested Categories',
            [
              _buildCategorySuggestion('Work', 'Professional tasks and projects', Icons.work, Colors.blue),
              _buildCategorySuggestion('Personal', 'Personal life and activities', Icons.person, Colors.green),
              _buildCategorySuggestion('Learning', 'Education and skill development', Icons.school, Colors.purple),
              _buildCategorySuggestion('Health', 'Fitness and wellness goals', Icons.favorite, Colors.red),
              _buildCategorySuggestion('Finance', 'Money management and budgeting', Icons.account_balance_wallet, Colors.orange),
            ],
          ),
          
          _buildGuideSection(
            'Organization Tips',
            [
              _buildTipCard('Color Coding', 'Use different colors for easy visual identification', Icons.palette, Colors.purple),
              _buildTipCard('Logical Grouping', 'Create categories that reflect your workflow', Icons.group_work, Colors.green),
              _buildTipCard('Keep It Simple', 'Avoid too many categories - aim for 5-10 main ones', Icons.straighten, Colors.blue),
            ],
          ),

          _buildActionButton(
            'Manage Categories',
            Icons.category,
            Colors.teal,
            () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const CategoryManagementScreen()),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDashboardGuide() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildGuideHeader(
            'Understanding Your Dashboard',
            'Get insights into your productivity and track your progress.',
            Icons.dashboard,
            Colors.indigo,
          ),
          const SizedBox(height: 24),
          
          _buildGuideSection(
            'Dashboard Features',
            [
              _buildFeature('Note Statistics', 'View counts of notes by status', Icons.bar_chart, Colors.blue),
              _buildFeature('Goal Progress', 'Track completion of your goals', Icons.trending_up, Colors.green),
              _buildFeature('Category Overview', 'See distribution across categories', Icons.pie_chart, Colors.orange),
              _buildFeature('Recent Activity', 'View your latest notes and updates', Icons.history, Colors.purple),
            ],
          ),
          
          _buildGuideSection(
            'Using Dashboard Insights',
            [
              _buildStep('1', 'Check daily/weekly progress summaries', Icons.calendar_today),
              _buildStep('2', 'Identify areas needing attention', Icons.priority_high),
              _buildStep('3', 'Track productivity patterns over time', Icons.show_chart),
              _buildStep('4', 'Celebrate completed goals and tasks', Icons.celebration),
              _buildStep('5', 'Plan future activities based on data', Icons.schedule),
            ],
          ),
          
          _buildGuideSection(
            'Dashboard Cards Explained',
            [
              _buildStatusExplanation('New', 'Recently created notes needing attention', Colors.purple),
              _buildStatusExplanation('In Progress', 'Notes you\'re actively working on', Colors.orange),
              _buildStatusExplanation('Completed', 'Finished tasks and accomplished goals', Colors.green),
              _buildStatusExplanation('Total', 'Overall count of all your notes', Colors.blue),
            ],
          ),
          
          _buildGuideSection(
            'Productivity Tips',
            [
              _buildTipCard('Daily Review', 'Check your dashboard daily to stay on track', Icons.today, Colors.green),
              _buildTipCard('Weekly Planning', 'Use insights to plan your upcoming week', Icons.event_note, Colors.blue),
              _buildTipCard('Goal Alignment', 'Ensure your notes support your goals', Icons.my_location, Colors.purple),
            ],
          ),

          _buildActionButton(
            'View Dashboard',
            Icons.dashboard,
            Colors.indigo,
            () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const MainDashboardPage()),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGuideHeader(String title, String subtitle, IconData icon, Color color) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color.withOpacity(0.1), color.withOpacity(0.05)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 40, color: color),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildGuideSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 16),
        ...children,
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildStep(String number, String description, IconData icon) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                number,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Icon(icon, color: Theme.of(context).colorScheme.primary, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              description,
              style: const TextStyle(
                fontSize: 16,
                color: Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeature(String title, String description, IconData icon, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[700],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategorySuggestion(String name, String description, IconData icon, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusExplanation(String status, String explanation, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              status,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              explanation,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[700],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(String text, IconData icon, Color color, VoidCallback onPressed) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 16),
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon),
        label: Text(text),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 2,
        ),
      ),
    );
  }

  Widget _buildTipCard(String title, String description, IconData icon, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color.withOpacity(0.1), color.withOpacity(0.05)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: color.withOpacity(0.8),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[700],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionFAB() {
    return FloatingActionButton.extended(
      onPressed: () => _showQuickActions(),
      icon: const Icon(Icons.rocket_launch),
      label: const Text('Quick Start'),
      backgroundColor: Theme.of(context).colorScheme.primary,
    );
  }

  void _showQuickActions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Quick Actions',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.note_add, color: Colors.blue),
              ),
              title: const Text('Create Your First Note'),
              subtitle: const Text('Start organizing your thoughts'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AddNoteScreen(selectedDate: DateTime.now()),
                  ),
                );
              },
            ),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.amber.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.emoji_events, color: Colors.amber),
              ),
              title: const Text('Set Your First Goal'),
              subtitle: const Text('Define what you want to achieve'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const GoalsScreen()),
                );
              },
            ),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.teal.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.category, color: Colors.teal),
              ),
              title: const Text('Create Categories'),
              subtitle: const Text('Organize your content effectively'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const CategoryManagementScreen()),
                );
              },
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}