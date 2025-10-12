import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

class UserGuideScreen extends StatelessWidget {
  const UserGuideScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('User Guide'),
        backgroundColor: Colors.deepPurple,
        elevation: 0,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.deepPurple.shade400,
              Colors.deepPurple.shade200,
            ],
          ),
        ),
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildWelcomeCard(),
              const SizedBox(height: 16),
              _buildSectionCard(
                icon: Icons.note_add,
                title: '📝 Notes & Categories',
                content: '''
• Create notes with title, description, and optional image
• Organize notes by custom categories (Work, Personal, Study, etc.)
• Add tags to notes for better organization
• Set status: To-Do, In Progress, or Completed
• View notes by status on your dashboard
• Search notes quickly using the search feature
• Edit or delete notes anytime
• All notes are stored locally and securely

💡 Tip: Create categories first to organize your notes better!
                ''',
                color: Colors.blue,
              ),
              const SizedBox(height: 16),
              _buildSectionCard(
                icon: Icons.flag,
                title: '🎯 Goals & Achievements',
                content: '''
• Set personal and professional goals
• Track progress with percentage indicators
• Add milestones to break down big goals
• Set target dates to stay on schedule
• Mark goals as completed when achieved
• View all goals in one dashboard
• Get motivated with progress visualization

💡 Tip: Break large goals into smaller milestones for better tracking!
                ''',
                color: Colors.orange,
              ),
              const SizedBox(height: 16),
              _buildSectionCard(
                icon: Icons.favorite,
                title: '🏥 Health Tracking',
                content: '''
• Track your daily steps and activity
• Monitor weight and calculate BMI automatically
• Log meals with calories and macros (protein, carbs, fats)
• Set health goals (steps target, weight target, etc.)
• View progress with beautiful charts and graphs
• Track mood daily with notes
• Get insights into your health trends

💡 Tip: Log your health data daily for accurate trends!
                ''',
                color: Colors.red,
              ),
              const SizedBox(height: 16),
              _buildSectionCard(
                icon: Icons.attach_money,
                title: '💰 Expense Tracking',
                content: '''
• Record income and expenses
• Categorize transactions (Food, Transport, Shopping, etc.)
• Set monthly budgets
• View spending patterns with charts
• Track daily, weekly, and monthly expenses
• Add notes to each transaction
• Export reports for analysis

💡 Tip: Set realistic budgets and review them monthly!
                ''',
                color: Colors.green,
              ),
              const SizedBox(height: 16),
              _buildSectionCard(
                icon: Icons.cake,
                title: '🎁 Treats & Rewards',
                content: '''
• Reward yourself for achieving goals
• Set treat goals (movies, dinner, shopping, etc.)
• Track completion of reward activities
• Motivate yourself with positive reinforcement
• Celebrate small wins along the way

💡 Tip: Set rewards for completing difficult tasks to stay motivated!
                ''',
                color: Colors.pink,
              ),
              const SizedBox(height: 16),
              _buildSectionCard(
                icon: Icons.settings,
                title: '⚙️ Settings & Customization',
                content: '''
• Customize app theme and appearance
• Manage notification preferences
• Backup and restore your data
• Export data to external storage
• Reset app data if needed
• Adjust privacy settings

💡 Tip: Enable notifications to stay on track with your goals!
                ''',
                color: Colors.grey,
              ),
              const SizedBox(height: 16),
              _buildProductivityTipsCard(),
              const SizedBox(height: 16),
              _buildShareAppCard(context),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomeCard() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            colors: [Colors.deepPurple.shade50, Colors.white],
          ),
        ),
        child: Column(
          children: [
            Icon(
              Icons.menu_book,
              size: 64,
              color: Colors.deepPurple,
            ),
            const SizedBox(height: 16),
            Text(
              'Welcome to Daily Notebook!',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.deepPurple.shade700,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Your all-in-one productivity companion for organizing notes, tracking goals, monitoring health, and managing expenses.',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey.shade700,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionCard({
    required IconData icon,
    required String title,
    required String content,
    required Color color,
  }) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ExpansionTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: color, size: 28),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.grey.shade800,
          ),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              content,
              style: TextStyle(
                fontSize: 15,
                color: Colors.grey.shade700,
                height: 1.6,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductivityTipsCard() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            colors: [Colors.amber.shade50, Colors.orange.shade50],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.lightbulb, color: Colors.orange, size: 32),
                const SizedBox(width: 12),
                Text(
                  'Productivity Tips',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.orange.shade800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildTipItem('📅', 'Review your notes and goals every morning'),
            _buildTipItem('✅', 'Start with 3 most important tasks each day'),
            _buildTipItem('🎯', 'Break big goals into weekly milestones'),
            _buildTipItem('🏃', 'Log your health data immediately after activities'),
            _buildTipItem('💰', 'Record expenses as soon as you spend'),
            _buildTipItem('🎁', 'Reward yourself for completing difficult tasks'),
            _buildTipItem('🌙', 'Review your day before bed and plan tomorrow'),
            _buildTipItem('📊', 'Check your progress weekly to stay motivated'),
          ],
        ),
      ),
    );
  }

  Widget _buildTipItem(String emoji, String tip) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(emoji, style: TextStyle(fontSize: 20)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              tip,
              style: TextStyle(
                fontSize: 15,
                color: Colors.grey.shade800,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShareAppCard(BuildContext context) {
    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            colors: [Colors.green.shade400, Colors.teal.shade400],
          ),
        ),
        child: Column(
          children: [
            Icon(Icons.share, size: 48, color: Colors.white),
            const SizedBox(height: 12),
            Text(
              'Love Daily Notebook?',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Share it with your friends and family!',
              style: TextStyle(
                fontSize: 16,
                color: Colors.white.withOpacity(0.9),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () => _shareApp(context),
              icon: const Icon(Icons.android, color: Colors.green),
              label: const Text('Share App'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: Colors.green.shade700,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _shareApp(BuildContext context) {
    const String playStoreLink = 
        'https://play.google.com/store/apps/details?id=com.dhananjay.dailynote';
    const String shareMessage = 
        '📝 Check out Daily Notebook - Your all-in-one productivity companion!\n\n'
        '✨ Features:\n'
        '• Notes & Categories\n'
        '• Goal Tracking\n'
        '• Health Monitoring\n'
        '• Expense Management\n'
        '• and much more!\n\n'
        'Download now: $playStoreLink';
    
    Share.share(shareMessage);
  }
}
